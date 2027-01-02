-module(newest_only).
-export([newest/1, next/0]).

%% Whatever comes is now the last one that we know of. Is there another?
newest(Last) ->
    receive
        {temperature, Degrees} -> newest(Degrees)
    after
        0 -> Last
    end.

next() ->
    receive {temperature, Degrees} -> newest(Degrees) end.
