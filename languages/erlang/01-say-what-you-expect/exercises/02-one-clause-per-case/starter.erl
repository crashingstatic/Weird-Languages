-module(one_clause_per_case).
-export([price/2]).

%% What does a ticket cost? Repair these clauses. There's more than one thing wrong with them.
price(_, _) -> 12;
price(_, Age) -> Age >= 65, 8;
price(monday, _) -> 5;
price(_, Age) -> Age < 6, 0.
