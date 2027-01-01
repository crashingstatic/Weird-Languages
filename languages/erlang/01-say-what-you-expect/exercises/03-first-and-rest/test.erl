-module(test).
-export([questions/0]).
-import(first_and_rest, [squeeze/1]).

questions() -> [
    {"No reports", fun() -> squeeze([]) end, []},
    {"One report", fun() -> squeeze([on]) end, [on]},
    {"Nothing repeated", fun() -> squeeze([on, off, on]) end, [on, off, on]},
    {"The same twice", fun() -> squeeze([on, on]) end, [on]},
    {"The same three times, and once more later", fun() -> squeeze([on, on, on, off, on]) end, [on, off, on]},
    {"Repeated at the end", fun() -> squeeze([on, off, off, off, off]) end, [on, off]},
    {"Any values will do", fun() -> squeeze([{on, 1}, {on, 1}, {on, 2}]) end, [{on, 1}, {on, 2}]}
].
