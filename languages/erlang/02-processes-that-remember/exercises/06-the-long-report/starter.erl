-module(the_long_report).
-export([start/1, sell/2, report/1]).

%% A new shop: a process. Report is a function of a list of items, and may take long.
start(_Report) -> ?___.

%% Sells an item, and returns the number of the receipt.
sell(_Shop, _Item) -> ?___.

%% The report about everything that has been sold so far.
report(_Shop) -> ?___.
