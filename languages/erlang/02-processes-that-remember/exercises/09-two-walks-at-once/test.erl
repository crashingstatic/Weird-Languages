-module(test).
-export([questions/0]).
-import(two_walks_at_once, [same/2]).
-import(lab, [within/2]).

questions() -> [
    {"Two trees with the same leaves", fun() -> same(walk([a, [b, c]]), walk([[a, b], [[], c]])) end, true},
    {"Another order", fun() -> same(walk([a, [b, c]]), walk([b, [a, c]])) end, false},
    {"The first one has more leaves", fun() -> same(walk([a, [b, c]]), walk([a, b])) end, false},
    {"The second one has more leaves", fun() -> same(walk([a]), walk([[a, a]])) end, false},
    {"No leaves at all", fun() -> {same(walk([]), walk([[], []])), same(walk([]), walk([a]))} end, {true, false}},
    {"10,000 leaves", fun() -> L = lists:seq(1, 10000), same(walk(L), walk([L, []])) end, true},
    {"Two walks that never end. Their third leaves differ",
     fun() -> within(1000, fun() -> same(never_ends([1, 2, 3]), never_ends([1, 2, 4])) end) end, false},
    {"How far did they go?",
     fun() ->
         A = steps(), B = steps(),
         within(1000, fun() -> same(counted(A, never_ends([1, 2, 3])), counted(B, never_ends([1, 2, 4]))) end),
         a_second_passes(),
         {how_many(A), how_many(B)}
     end, {3, 3}},
    {"One is over after two leaves, and the other one never",
     fun() -> within(1000, fun() -> same(walk([1, 2]), never_ends([1, 2])) end) end, false}
].

%% A walk through a list of leaves and other lists
walk(Tree) -> fun(Visit) -> visit_all(Tree, Visit) end.
visit_all([First | Rest], Visit) -> visit_all(First, Visit), visit_all(Rest, Visit);
visit_all([], _) -> ok;
visit_all(Leaf, Visit) -> Visit(Leaf).

%% A walk that begins with these leaves, and goes on with more, forever
never_ends(Leaves) -> fun(Visit) -> [Visit(Leaf) || Leaf <- Leaves], and_on(Visit) end.
and_on(Visit) -> Visit(more), and_on(Visit).

%% The same walk, but it counts its leaves.
counted(Steps, Walk) -> fun(Visit) -> Walk(fun(Leaf) -> counters:add(Steps, 1, 1), Visit(Leaf) end) end.
steps() -> counters:new(1, []).
how_many(Steps) -> counters:get(Steps, 1).

a_second_passes() -> timer:sleep(1000).
