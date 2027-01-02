-module(test).
-export([questions/0]).
-import(one_ticket_each, [new/1, value/1, change/2]).
-import(lab, [rush/2]).

questions() -> [
    {"A new cell", fun() -> value(new(5)) end, 5},
    {"Two changes",
     fun() -> C = new(5), {change(C, fun(N) -> N * 2 end), change(C, fun(N) -> N + 1 end)} end, {10, 11}},
    {"What's in it afterward", fun() -> C = new(5), change(C, fun(N) -> N * 2 end), value(C) end, 10},
    {"Any value will do",
     fun() -> C = new([]), change(C, fun(L) -> [a | L] end), change(C, fun(L) -> [b | L] end), value(C) end, [b, a]},
    {"Ten changes at the same moment",
     fun() ->
         C = new(0),
         Answers = rush(C, [fun() -> change(C, fun(N) -> N + 1 end) end || _ <- lists:seq(1, 10)]),
         {lists:sort(Answers), value(C)}
     end, {[1, 2, 3, 4, 5, 6, 7, 8, 9, 10], 10}},
    {"Two changes at the same moment, and each prints a ticket. How many tickets?",
     fun() ->
         C = new(0), Printer = printer(),
         Change = fun(N) -> print(Printer), N + 1 end,
         rush(C, [fun() -> change(C, Change) end, fun() -> change(C, Change) end]),
         tickets(Printer)
     end, 2}
].

%% A printer that counts its tickets.
printer() -> counters:new(1, []).
print(Printer) -> counters:add(Printer, 1, 1).
tickets(Printer) -> counters:get(Printer, 1).
