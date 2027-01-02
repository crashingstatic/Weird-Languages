-module(newest_only).
-export([newest/1, next/0]).

%% The newest temperature that has arrived by now, or Last if there's none. Replace each ?___.
newest(Last) ->
    receive
        ?___ -> ?___
    after
        ?___ -> ?___
    end.

%% Waits for a temperature if there's none, and returns the newest.
next() ->
    receive ?___ -> ?___ end.
