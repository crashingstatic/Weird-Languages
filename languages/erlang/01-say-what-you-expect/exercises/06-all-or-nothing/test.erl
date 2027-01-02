-module(test).
-export([questions/0]).
-import(all_or_nothing, [run/2]).

questions() -> [
    {"Nothing to do", fun() -> run([], #{ann => 100}) end, #{ann => 100}},
    {"One payment", fun() -> run([[{ann, bob, 30}]], #{ann => 100, bob => 0}) end, #{ann => 70, bob => 30}},
    {"Not enough money", fun() -> run([[{ann, bob, 130}]], #{ann => 100, bob => 0}) end, #{ann => 100, bob => 0}},
    {"One batch fails, and the next one doesn't",
     fun() -> run([[{ann, bob, 130}], [{ann, bob, 10}]], #{ann => 100, bob => 0}) end, #{ann => 90, bob => 10}},
    {"The second payment fails. What about the first?",
     fun() -> run([[{ann, bob, 30}, {bob, cat, 500}], [{ann, cat, 5}]], #{ann => 100, bob => 0, cat => 0}) end,
     #{ann => 95, bob => 0, cat => 5}},
    {"Nobody knows Zoe",
     fun() -> run([[{ann, bob, 30}, {ann, zoe, 10}], [{zoe, ann, 10}]], #{ann => 100, bob => 0}) end,
     #{ann => 100, bob => 0}},
    {"Each payment is possible, but not both",
     fun() -> run([[{ann, bob, 60}, {ann, cat, 60}]], #{ann => 100, bob => 0, cat => 0}) end,
     #{ann => 100, bob => 0, cat => 0}},
    {"Bob passes on what he has just got",
     fun() -> run([[{ann, bob, 50}, {bob, cat, 50}]], #{ann => 100, bob => 0, cat => 0}) end,
     #{ann => 50, bob => 0, cat => 50}},
    {"Ann pays herself. Is she richer now?",
     fun() -> run([[{ann, ann, 10}]], #{ann => 100}) end, #{ann => 100}}
].
