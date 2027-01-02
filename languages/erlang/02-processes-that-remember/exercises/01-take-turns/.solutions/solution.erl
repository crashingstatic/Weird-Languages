-module(take_turns).
-export([count/2]).

%% Starts two processes that count to Last together, and returns their pids. Both begin by waiting, so
%% somebody else has to make the first move.
count(Last, Say) ->
    Odd = spawn(fun() -> receive {meet, Even} -> player(1, Last, Even, Say) end end),
    Even = spawn(fun() -> player(2, Last, Odd, Say) end),
    Odd ! {meet, Even},
    Odd ! your_turn,
    {Odd, Even}.

%% Says N, and then every second number after it. Other is the pid of the other player.
player(N, Last, Other, Say) when N =< Last ->
    receive your_turn -> ok end,
    Say(N),
    Other ! your_turn,
    player(N + 2, Last, Other, Say);
player(_, _, _, _) -> done.
