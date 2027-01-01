-module(test).
-export([questions/0]).
-import(change_the_past, [balance/1, correct/3]).

questions() -> [
    {"A new account", fun() -> balance([]) end, 0},
    {"In and out", fun() -> balance([{in, 100}, {out, 30}]) end, 70},
    {"One is refused", fun() -> balance([{in, 100}, {out, 130}, {out, 30}]) end, 70},
    {"Down to the last coin", fun() -> balance([{in, 100}, {out, 100}]) end, 0},
    {"Entry 1 was 90, and not 100", fun() -> correct(1, {in, 90}, [{in, 100}, {out, 30}]) end, {60, []}},
    {"Entry 2 was 10, and not 50. Was there enough for entry 3?",
     fun() -> correct(2, {in, 10}, [{in, 100}, {in, 50}, {out, 120}]) end, {110, [3]}},
    {"Entry 1 was 200. Entry 2 wasn't refused, then. And entry 3?",
     fun() -> correct(1, {in, 200}, [{in, 100}, {out, 150}, {out, 80}]) end, {50, [2, 3]}},
    {"The refused entry itself was wrong",
     fun() -> correct(2, {out, 50}, [{in, 100}, {out, 130}]) end, {50, [2]}},
    {"It was a deposit, and not a withdrawal",
     fun() -> correct(2, {in, 30}, [{in, 100}, {out, 30}, {out, 120}]) end, {10, [3]}}
].
