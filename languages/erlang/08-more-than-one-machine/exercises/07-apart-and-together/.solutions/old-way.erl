-module(apart_and_together).
-export([new/0, enter/2, leave/2, merge/2, inside/1]).

%% How many are inside.
new() -> 0.

enter(_, Count) -> Count + 1.

leave(_, Count) -> Count - 1.

merge(Count1, Count2) -> Count1 + Count2.

inside(Count) -> Count.
