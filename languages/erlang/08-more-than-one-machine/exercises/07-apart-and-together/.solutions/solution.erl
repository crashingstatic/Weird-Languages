-module(apart_and_together).
-export([new/0, enter/2, leave/2, merge/2, inside/1]).

%% For each door, how many have come in and gone out there, ever. Both numbers only grow.
new() -> #{}.

enter(Door, Count) -> add(Door, {1, 0}, Count).

leave(Door, Count) -> add(Door, {0, 1}, Count).

add(Door, {In, Out}, Count) ->
    maps:update_with(Door, fun({I, O}) -> {I + In, O + Out} end, {In, Out}, Count).

%% Only one computer counts at a door, so the higher number is the newer one.
merge(Count1, Count2) ->
    maps:merge_with(fun(_, {I1, O1}, {I2, O2}) -> {max(I1, I2), max(O1, O2)} end, Count1, Count2).

inside(Count) -> lists:sum([In - Out || {In, Out} <- maps:values(Count)]).
