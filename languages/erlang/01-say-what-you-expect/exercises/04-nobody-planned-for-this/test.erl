-module(test).
-export([questions/0]).
-import(nobody_planned_for_this, [balance/1]).

questions() -> [
    {"A new account", fun() -> balance([]) end, 0},
    {"Some money in, and some out", fun() -> balance([{in, 100}, {out, 30}]) end, 70},
    {"Accounts can be overdrawn", fun() -> balance([{in, 10}, {out, 30}, {in, 5}]) end, -15},
    {"Someone adds a new kind of entry. What does the customer see?",
     fun() -> balance([{in, 100}, {transfer, 5}, {out, 30}]) end, {crash, {transfer, 5}}},
    {"An entry with a typing mistake",
     fun() -> balance([{in, 100}, {ot, 30}]) end, {crash, {ot, 30}}},
    {"A deposit of less than nothing",
     fun() -> balance([{in, 100}, {in, -40}]) end, {crash, {in, -40}}}
].
