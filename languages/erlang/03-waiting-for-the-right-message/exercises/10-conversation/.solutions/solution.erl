-module(conversation).
-export([greet/2]).

%% One client, from the first question to the last. How far we are is the line that this process is in.
greet(Send, Check) ->
    say(Send, <<"name?">>),
    {Name, More} = hear({[], frames:new()}),
    say(Send, <<"password?">>),
    {Password, {Packets, Receiver}} = hear(More),
    case Check(Name, Password) of
        true ->
            say(Send, <<"welcome, ", Name/binary>>),
            {welcome, Name, Packets, Receiver};
        false ->
            say(Send, <<"no">>),
            goodbye
    end.

say(Send, Text) -> Send(read_a_header:write(1, Text)).

%% The next text, and what has come after it. It waits only if there isn't a whole packet yet.
hear({[{1, Text} | Packets], Receiver}) -> {Text, {Packets, Receiver}};
hear({[], Receiver}) -> receive {bytes, Bytes} -> hear(frames:feed(Bytes, Receiver)) end.
