-module(relay).
-export([start/2]).

%% Four kinds of processes: one that waits for clients, one room, and for each client one that talks to them
%% and one that listens. The last two live and die together. Nobody else dies with them.

%% start(Check, Commands): starts a relay, and returns its port number.
start(Check, Commands) ->
    Me = self(),
    Relay = spawn(fun() ->
        {ok, Listener} = gen_tcp:listen(0, [binary, {active, false}, {ip, {127, 0, 0, 1}}]),
        {ok, Port} = inet:port(Listener),
        Me ! {self(), Port},
        Room = spawn_link(fun() -> room([]) end),
        accept(Listener, fun(Socket) -> client(Socket, Room, Check, Commands) end)
    end),
    receive {Relay, Port} -> Port end.

%% Waits for clients, and does nothing else. What happens to a client happens in their own process.
accept(Listener, Client) ->
    {ok, Socket} = gen_tcp:accept(Listener),
    Owner = spawn(fun() -> receive it_is_yours -> Client(Socket) end end),
    ok = gen_tcp:controlling_process(Socket, Owner),
    Owner ! it_is_yours,
    accept(Listener, Client).

%% One client, from the greeting to the end. If anything crashes in here, this process is gone, and the socket
%% with it.
client(Socket, Room, Check, Commands) ->
    Me = self(),
    spawn_link(fun() -> listen(Socket, Me) end),
    Send = fun(Bytes) -> ok = gen_tcp:send(Socket, Bytes) end,
    case conversation:greet(Send, Check) of
        {welcome, Name, Packets, Receiver} ->
            Room ! {join, self()},
            chat(Packets, Receiver, {Name, Send, Room, Commands});
        goodbye ->
            gen_tcp:close(Socket)
    end.

%% Passes on what the client sends. When they're gone, the other process has to go too, whatever it's doing.
listen(Socket, Client) ->
    case gen_tcp:recv(Socket, 0) of
        {ok, Bytes} -> Client ! {bytes, Bytes}, listen(Socket, Client);
        {error, Why} -> exit({client_gone, Why})
    end.

chat([{1, Text} | Packets], Receiver, {Name, Send, Room, Commands} = Client) ->
    case Commands of
        #{Text := Command} -> say(Send, Command(Name));
        #{} -> Room ! {say, self(), <<Name/binary, ": ", Text/binary>>}
    end,
    chat(Packets, Receiver, Client);
chat([], Receiver, {_, Send, _, _} = Client) ->
    receive
        {bytes, Bytes} ->
            {Packets, NewReceiver} = frames:feed(Bytes, Receiver),
            chat(Packets, NewReceiver, Client);
        {hear, Text} ->
            say(Send, Text),
            chat([], Receiver, Client)
    end.

say(Send, Text) -> Send(read_a_header:write(1, Text)).

%% The room knows who's there, and watches them.
room(Clients) ->
    receive
        {join, Client} ->
            monitor(process, Client),
            room([Client | Clients]);
        {say, Who, Text} ->
            [Client ! {hear, Text} || Client <- Clients, Client =/= Who],
            room(Clients);
        {'DOWN', _, _, Client, _} ->
            room(lists:delete(Client, Clients))
    end.
