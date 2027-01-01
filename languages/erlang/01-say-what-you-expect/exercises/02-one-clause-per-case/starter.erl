-module(one_clause_per_case).
-export([leap/1, price/2]).

%% Is it a leap year? Replace each ?___.
leap(Year) when ?___ -> ?___;
leap(Year) when ?___ -> ?___;
leap(Year) -> ?___.

%% What does a ticket cost? Replace this by four clauses, one for each sentence.
price(_Day, _Age) -> ?___.
