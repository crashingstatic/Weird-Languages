-module(missing_or_broken).
-export([find/2]).

%% {ok, Value}, or missing. The second clause only skips what's really a pair.
find(Name, [{Name, Value} | _]) -> {ok, Value};
find(Name, [{_, _} | Rest]) -> find(Name, Rest);
find(_, []) -> missing.
