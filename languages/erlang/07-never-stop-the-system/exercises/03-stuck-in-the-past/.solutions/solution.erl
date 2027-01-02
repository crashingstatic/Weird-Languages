-module(stuck_in_the_past).
-export([open/0, visitor/1, north/1, south/1, west/2, one_more/1]).

%% Three gates, each with a process that counts visitors. What a process keeps for the next day must be the
%% name of a function, and not the function as it is now.
open() ->
    North = spawn(fun() -> north(0) end),
    South = spawn(fun() -> south(0) end),
    West = spawn(fun() -> west(0, fun stuck_in_the_past:one_more/1) end),
    [North, South, West].

north(Count) ->
    receive {visitor, From, Ref} -> From ! {Ref, Count + 1} end,
    stuck_in_the_past:north(Count + 1).

south(Count) ->
    receive {visitor, From, Ref} -> From ! {Ref, Count + 1} end,
    stuck_in_the_past:south(Count + 1).

%% This gate is told how to count.
west(Count, Next) ->
    receive {visitor, From, Ref} -> From ! {Ref, Next(Count)} end,
    stuck_in_the_past:west(Next(Count), Next).

one_more(Count) -> Count + 1.

%% Somebody comes through this gate. How many have there been?
visitor(Gate) ->
    Ref = monitor(process, Gate),
    Gate ! {visitor, self(), Ref},
    receive
        {Ref, Count} -> demonitor(Ref, [flush]), Count;
        {'DOWN', Ref, process, Gate, _} -> gone
    end.
