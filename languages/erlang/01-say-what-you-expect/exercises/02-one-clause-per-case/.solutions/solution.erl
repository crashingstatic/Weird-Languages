-module(one_clause_per_case).
-export([price/2]).

%% What does a ticket cost? "Always" comes before "everyone", and that before the rest.
price(_, Age) when Age < 6 -> 0;
price(monday, _) -> 5;
price(_, Age) when Age >= 65 -> 8;
price(_, _) -> 12.
