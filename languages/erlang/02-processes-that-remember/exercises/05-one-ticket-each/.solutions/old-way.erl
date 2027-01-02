-module(one_ticket_each).
-export([new/1, value/1, change/2]).

%% The value has a version number. A new value is only accepted from someone who has seen the latest one.
new(Value) -> spawn(fun() -> loop(1, Value) end).

loop(Version, Value) ->
    receive
        {Who, get} -> Who ! {self(), {Version, Value}}, loop(Version, Value);
        {Who, {set, Version, New}} -> Who ! {self(), ok}, loop(Version + 1, New);
        {Who, {set, _, _}} -> Who ! {self(), too_late}, loop(Version, Value)
    end.

ask(Cell, Question) ->
    Cell ! {self(), Question},
    receive {Cell, Answer} -> Answer end.

value(Cell) -> {_, Value} = ask(Cell, get), Value.

%% Somebody else was faster? Then try again with what they left.
change(Cell, Fun) ->
    {Version, Value} = ask(Cell, get),
    New = Fun(Value),
    case ask(Cell, {set, Version, New}) of
        ok -> New;
        too_late -> change(Cell, Fun)
    end.
