-module(stop_anything).
-export([run/2]).

%% Runs Fun for at most Ms milliseconds: {ok, Value}, {crashed, Why}, or too_long. Then it's over, in any
%% case.
run(_Fun, _Ms) -> ?___.
