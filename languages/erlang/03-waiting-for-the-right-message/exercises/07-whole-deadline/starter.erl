-module(whole_deadline).
-export([read/2]).

%% Waits for one request, for Ms milliseconds at most: {ok, Lines}, without the empty one, or too_late.
read(_Clock, _Ms) -> ?___.
