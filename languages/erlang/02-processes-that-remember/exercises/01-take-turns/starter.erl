-module(take_turns).
-export([count/2]).

%% Starts two processes that count to Last together, and returns their pids. Replace each ?___.
count(Last, Say) ->
    Odd = spawn(fun() -> receive {meet, Even} -> player(1, Last, Even, Say) end end),
    Even = spawn(fun() -> player(2, Last, Odd, Say) end),
    Odd ! {meet, Even},
    ?___,
    {Odd, Even}.

%% Says N, and then every second number after it. Other is the pid of the other player.
player(N, Last, Other, Say) when N =< Last ->
    ?___,
    Say(N),
    ?___,
    player(N + 2, Last, Other, Say);
player(_, _, _, _) -> done.
