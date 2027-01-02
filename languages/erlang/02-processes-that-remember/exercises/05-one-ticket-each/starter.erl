-module(one_ticket_each).
-export([new/1, value/1, change/2]).

%% A new cell with this value in it: a process.
new(_Value) -> ?___.

%% What's in the cell.
value(_Cell) -> ?___.

%% Puts Fun(Value) in the place of Value, and returns it. Fun runs once.
change(_Cell, _Fun) -> ?___.
