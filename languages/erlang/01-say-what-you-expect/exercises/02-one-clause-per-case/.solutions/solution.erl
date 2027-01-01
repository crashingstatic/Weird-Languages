-module(one_clause_per_case).
-export([leap/1, price/2]).

%% Is it a leap year? The rarest case comes first.
leap(Year) when Year rem 400 =:= 0 -> true;
leap(Year) when Year rem 100 =:= 0 -> false;
leap(Year) -> Year rem 4 =:= 0.

%% What does a ticket cost? "Always" comes before "everyone", and that before the rest.
price(_, Age) when Age < 6 -> 0;
price(monday, _) -> 5;
price(_, Age) when Age >= 65 -> 8;
price(_, _) -> 12.
