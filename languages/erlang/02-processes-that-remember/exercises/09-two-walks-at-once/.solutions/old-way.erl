-module(two_walks_at_once).
-export([same/2]).

%% Write down the leaves of each walk, and compare the two lists.
same(WalkA, WalkB) -> leaves(WalkA) =:= leaves(WalkB).

leaves(Walk) ->
    List = spawn(fun() -> collect([]) end),
    Walk(fun(Leaf) -> List ! {leaf, Leaf} end),
    List ! {all, self()},
    receive {List, Leaves} -> Leaves end.

collect(Leaves) ->
    receive
        {leaf, Leaf} -> collect([Leaf | Leaves]);
        {all, Who} -> Who ! {self(), lists:reverse(Leaves)}
    end.
