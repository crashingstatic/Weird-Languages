-module(test).
-export([questions/0]).
-import(one_clause_per_case, [leap/1, price/2]).

questions() -> [
    {"An ordinary year", fun() -> leap(2023) end, false},
    {"Every fourth year", fun() -> leap(2024) end, true},
    {"The start of a century", fun() -> leap(1900) end, false},
    {"Every 400 years", fun() -> leap(2000) end, true},
    {"An ordinary ticket", fun() -> price(friday, 30) end, 12},
    {"The day before the 65th birthday", fun() -> price(friday, 64) end, 12},
    {"The 65th birthday", fun() -> price(friday, 65) end, 8},
    {"On a Monday", fun() -> price(monday, 30) end, 5},
    {"A grandmother on a Monday", fun() -> price(monday, 70) end, 5},
    {"A child", fun() -> price(friday, 5) end, 0},
    {"A child on a Monday", fun() -> price(monday, 5) end, 0},
    {"The 6th birthday", fun() -> price(friday, 6) end, 12}
].
