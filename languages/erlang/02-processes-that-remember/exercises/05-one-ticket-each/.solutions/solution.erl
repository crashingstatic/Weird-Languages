-module(one_ticket_each).
-export([new/1, value/1, change/2]).

%% A new cell with this value in it: a process.
new(Value) -> spawn(fun() -> loop(Value) end).

%% Looking is a change that changes nothing.
value(Cell) -> change(Cell, fun(Value) -> Value end).

%% The function goes to the value, and not the other way around.
change(Cell, Fun) ->
    Cell ! {self(), Fun},
    receive {Cell, Value} -> Value end.

loop(Value) ->
    receive
        {Who, Fun} ->
            New = Fun(Value),
            Who ! {self(), New},
            loop(New)
    end.
