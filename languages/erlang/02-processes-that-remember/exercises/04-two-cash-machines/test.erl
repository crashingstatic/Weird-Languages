-module(test).
-export([questions/0]).
-import(two_cash_machines, [open/1, balance/1, pay_in/2, take/2]).
-import(lab, [rush/2]).

questions() -> [
    {"A new account", fun() -> balance(open(100)) end, 100},
    {"Some money in, and some out",
     fun() -> A = open(100), {pay_in(A, 20), take(A, 50), balance(A)} end, {ok, ok, 70}},
    {"Everything", fun() -> A = open(100), {take(A, 100), balance(A)} end, {ok, 0}},
    {"Too much, and then less",
     fun() -> A = open(100), {take(A, 101), take(A, 60), balance(A)} end, {refused, ok, 40}},
    {"Two accounts",
     fun() -> A = open(100), B = open(7), take(A, 30), pay_in(B, 1), {balance(A), balance(B)} end, {70, 8}},
    {"Two cash machines, at the same moment",
     fun() ->
         A = open(100),
         lists:sort(rush(A, [fun() -> take(A, 100) end, fun() -> take(A, 100) end]))
     end, [ok, refused]},
    {"Five take 30 each, at the same moment",
     fun() ->
         A = open(100),
         Answers = rush(A, [fun() -> take(A, 30) end || _ <- lists:seq(1, 5)]),
         {lists:sort(Answers), balance(A)}
     end, {[ok, ok, ok, refused, refused], 10}},
    {"Ten pay in 10 each, at the same moment",
     fun() ->
         A = open(0),
         rush(A, [fun() -> pay_in(A, 10) end || _ <- lists:seq(1, 10)]),
         balance(A)
     end, 100}
].
