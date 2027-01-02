-module(everyone_goes).
-export([all/2]).

%% Runs Fun for each item at the same time: {ok, Results} in the order of the items, or {failed, Why} at
%% the first crash. Nobody works on something that no one wants any more.
all(_Fun, _Items) -> ?___.
