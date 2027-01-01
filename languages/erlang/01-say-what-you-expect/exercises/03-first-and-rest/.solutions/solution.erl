-module(first_and_rest).
-export([squeeze/1]).

%% Of equal neighbors, only one stays.
squeeze([X, X | Rest]) -> squeeze([X | Rest]);
squeeze([X | Rest]) -> [X | squeeze(Rest)];
squeeze([]) -> [].
