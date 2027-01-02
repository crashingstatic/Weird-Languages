-module(two_walks_at_once).
-export([same/2]).

%% same(WalkA, WalkB): do these two walks meet the same leaves, in the same order?
same(WalkA, WalkB) -> compare(start(WalkA), start(WalkB)).

compare(A, B) ->
    case {next(A), next(B)} of
        {the_end, the_end} -> true;
        {Leaf, Leaf} -> compare(A, B);
        {_, _} -> false
    end.

%% Each walk gets a process, and only goes on when somebody asks for the next leaf. The walk doesn't know
%% that: it has called a function, and the function takes its time.
start(Walk) ->
    Me = self(),
    spawn(fun() ->
        wait(),
        Walk(fun(Leaf) -> Me ! {self(), {leaf, Leaf}}, wait() end),
        Me ! {self(), the_end}
    end).

wait() -> receive next -> ok end.

next(Walk) ->
    Walk ! next,
    receive {Walk, Answer} -> Answer end.
