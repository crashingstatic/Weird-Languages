-module(pick_what_you_need).
-export([build/1, next/0]).

%% Builds the bike of this order. Replace each ?___.
build(Number) ->
    receive ?___ -> finish(Number, Frame) end.

%% Builds the bike whose frame comes first, whichever order that is.
next() ->
    receive ?___ -> {Number, finish(Number, Frame)} end.

%% There's a frame already. What else does this bike need?
finish(Number, Frame) ->
    Wheels = receive ?___ -> ?___ end,
    Saddle = receive ?___ -> ?___ end,
    {bike, Frame, Wheels, Saddle}.
