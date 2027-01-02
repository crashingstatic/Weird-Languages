-module(pick_what_you_need).
-export([build/1, next/0]).

%% Number has a value already, so only a frame with the same number fits.
build(Number) ->
    receive {frame, Number, Frame} -> finish(Number, Frame) end.

%% Here it has none, so any frame fits, and then Number is known.
next() ->
    receive {frame, Number, Frame} -> {Number, finish(Number, Frame)} end.

finish(Number, Frame) ->
    Wheels = receive {wheels, Number, Inches} -> Inches end,
    Saddle = receive {saddle, Number, Kind} -> Kind end,
    {bike, Frame, Wheels, Saddle}.
