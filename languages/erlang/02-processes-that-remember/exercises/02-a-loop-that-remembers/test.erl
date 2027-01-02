-module(test).
-export([questions/0]).
-import(a_loop_that_remembers, [start/0, add/2, undo/1, value/1]).

questions() -> [
    {"A new counter", fun() -> value(start()) end, 0},
    {"Two groups of visitors", fun() -> C = start(), add(C, 2), add(C, 30), value(C) end, 32},
    {"Looking twice", fun() -> C = start(), add(C, 2), {value(C), value(C)} end, {2, 2}},
    {"A mistake", fun() -> C = start(), add(C, 2), add(C, 30), undo(C), add(C, 3), value(C) end, 5},
    {"Two mistakes", fun() -> C = start(), add(C, 7), add(C, 20), add(C, 30), undo(C), undo(C), value(C) end, 7},
    {"Looking isn't a change", fun() -> C = start(), add(C, 7), add(C, 20), value(C), undo(C), value(C) end, 7},
    {"Nothing to take back", fun() -> C = start(), undo(C), add(C, 4), value(C) end, 4},
    {"Pressed too often", fun() -> C = start(), add(C, 4), undo(C), undo(C), undo(C), add(C, 5), value(C) end, 5},
    {"Two counters",
     fun() -> A = start(), B = start(), add(A, 1), add(B, 10), add(A, 1), undo(B), {value(A), value(B)} end, {2, 0}}
].
