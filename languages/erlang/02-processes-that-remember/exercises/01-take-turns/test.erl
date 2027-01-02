-module(test).
-export([questions/0]).
-import(take_turns, [count/2]).
-import(lab, [wait_until/1, gone/1]).

questions() -> [
    {"From 1 to 10", fun() -> heard(count(10, aloud())) end, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]},
    {"From 1 to 7", fun() -> heard(count(7, aloud())) end, [1, 2, 3, 4, 5, 6, 7]},
    {"Only one of them has a number", fun() -> heard(count(1, aloud())) end, [1]},
    {"A longer one", fun() -> heard(count(500, aloud())) =:= lists:seq(1, 500) end, true},
    {"Is either of them still waiting for something at the end?",
     fun() ->
         {Odd, Even} = count(4, aloud()),
         [1, 2, 3, 4] = heard({Odd, Even}),
         {gone(Odd), gone(Even)}
     end, {true, true}}
].

%% A Say that asks the test before it returns. So the test decides how long it takes.
aloud() ->
    Me = self(),
    fun(N) -> Me ! {say, self(), N}, receive {said, Me} -> ok end end.

%% What the two say, until nothing happens any more. Each number takes until the other player can't do
%% anything either. If both speak at the same time, the higher number is heard first.
heard(Players) ->
    wait_until(fun() -> nothing_moves(Players) end),
    case lists:reverse(lists:sort(speaking())) of
        [] -> [];
        [{N, Who} | Others] ->
            Me = self(),
            [Me ! {say, Other, M} || {M, Other} <- Others],
            Who ! {said, Me},
            [N | heard(Players)]
    end.

speaking() -> receive {say, Who, N} -> [{N, Who} | speaking()] after 0 -> [] end.

nothing_moves({Odd, Even}) ->
    Before = [what(Odd), what(Even)],
    lists:all(fun(W) -> W =:= undefined orelse hd(W) =:= {status, waiting} end, Before)
        andalso Before =:= [what(Odd), what(Even)].
what(Pid) -> process_info(Pid, [status, reductions]).
