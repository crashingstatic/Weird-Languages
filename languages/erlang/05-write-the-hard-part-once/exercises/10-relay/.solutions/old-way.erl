-module(relay).
-export([start/2]).

%% An event loop, as with select() or epoll: one process for all sockets, and a table that says how far each
%% client has come. An error is caught where it happens, and only that client is disconnected.
start(Check, Commands) ->
    Me = self(),
    Loop = spawn(fun() -> loop(#{}, Check, Commands) end),
    spawn(fun() ->
        {ok, Listener} = gen_tcp:listen(0, [binary, {active, false}, {ip, {127, 0, 0, 1}}]),
        {ok, Port} = inet:port(Listener),
        Me ! {Loop, Port},
        accept(Listener, Loop)
    end),
    receive {Loop, Port} -> Port end.

accept(Listener, Loop) ->
    {ok, Socket} = gen_tcp:accept(Listener),
    ok = gen_tcp:controlling_process(Socket, Loop),
    Loop ! {connected, Socket},
    accept(Listener, Loop).

loop(Clients, Check, Commands) ->
    receive
        {connected, Socket} ->
            say(Socket, <<"name?">>),
            inet:setopts(Socket, [{active, true}]),
            loop(Clients#{Socket => {wants_name, frames:new()}}, Check, Commands);
        {tcp, Socket, Bytes} when is_map_key(Socket, Clients) ->
            #{Socket := {State, Receiver}} = Clients,
            try
                {Packets, NewReceiver} = frames:feed(Bytes, Receiver),
                Others = [S || S := {{chats, _}, _} <- Clients, S =/= Socket],
                Step = fun(Packet, S) -> packet(Packet, S, Socket, Others, Check, Commands) end,
                NewState = lists:foldl(Step, State, Packets),
                loop(Clients#{Socket := {NewState, NewReceiver}}, Check, Commands)
            catch
                _:_ ->
                    gen_tcp:close(Socket),
                    loop(maps:remove(Socket, Clients), Check, Commands)
            end;
        {tcp_closed, Socket} ->
            loop(maps:remove(Socket, Clients), Check, Commands);
        _ ->
            loop(Clients, Check, Commands)
    end.

packet({1, Name}, wants_name, Socket, _, _, _) ->
    say(Socket, <<"password?">>),
    {wants_password, Name};
packet({1, Password}, {wants_password, Name}, Socket, _, Check, _) ->
    case Check(Name, Password) of
        true -> say(Socket, <<"welcome, ", Name/binary>>), {chats, Name};
        false -> say(Socket, <<"no">>), throw(goodbye)
    end;
packet({1, Text}, {chats, Name}, Socket, Others, _, Commands) ->
    case Commands of
        #{Text := Command} -> say(Socket, Command(Name));
        #{} -> [say(Other, <<Name/binary, ": ", Text/binary>>) || Other <- Others]
    end,
    {chats, Name}.

say(Socket, Text) -> gen_tcp:send(Socket, read_a_header:write(1, Text)).
