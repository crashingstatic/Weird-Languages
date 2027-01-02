-module(conversation).
-export([greet/2]).

%% One event loop for all clients, with a table of how far each of them has come. No process per client:
%% that would be a waste for somebody who mostly waits.
greet(Send, Check) ->
    Loop = event_loop(),
    Loop ! {connected, self(), Send, Check},
    pass_on(Loop).

%% What comes from this client goes to the loop, until the loop says that it's over.
pass_on(Loop) ->
    receive
        {bytes, Bytes} -> Loop ! {bytes, self(), Bytes}, pass_on(Loop);
        {done, Loop, Result} -> Result
    end.

%% The loop starts with the first client.
event_loop() ->
    case whereis(event_loop) of
        undefined ->
            Loop = spawn(fun() -> receive start -> loop(#{}) end end),
            try register(event_loop, Loop), Loop ! start, Loop
            catch error:badarg -> event_loop()
            end;
        Loop -> Loop
    end.

loop(Clients) ->
    receive
        {connected, Pid, Send, Check} ->
            say(Send, <<"name?">>),
            loop(Clients#{Pid => {wants_name, Send, Check, frames:new()}});
        {bytes, Pid, Bytes} ->
            #{Pid := {State, Send, Check, Receiver}} = Clients,
            {Packets, Next} = frames:feed(Bytes, Receiver),
            case step(State, Packets, Send, Check) of
                {over, goodbye, _} ->
                    Pid ! {done, self(), goodbye},
                    loop(maps:remove(Pid, Clients));
                {over, Name, Rest} ->
                    Pid ! {done, self(), {welcome, Name, Rest, Next}},
                    loop(maps:remove(Pid, Clients));
                NewState ->
                    loop(Clients#{Pid := {NewState, Send, Check, Next}})
            end
    end.

step(State, [], _, _) -> State;
step(wants_name, [{1, Name} | Rest], Send, Check) ->
    say(Send, <<"password?">>),
    step({wants_password, Name}, Rest, Send, Check);
step({wants_password, Name}, [{1, Password} | Rest], Send, Check) ->
    case Check(Name, Password) of
        true -> say(Send, <<"welcome, ", Name/binary>>), {over, Name, Rest};
        false -> say(Send, <<"no">>), {over, goodbye, Rest}
    end.

say(Send, Text) -> Send(read_a_header:write(1, Text)).
