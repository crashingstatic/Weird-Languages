-module(apart_and_together).
-export([new/0, enter/2, leave/2, merge/2, inside/1]).

%% A count before anybody came.
new() -> ?___.

%% Somebody came in at this door. Returns the new count.
enter(Door, Count) -> ?___.

%% Somebody went out at this door. Returns the new count.
leave(Door, Count) -> ?___.

%% What two computers know together.
merge(Count1, Count2) -> ?___.

%% How many people are inside?
inside(Count) -> ?___.
