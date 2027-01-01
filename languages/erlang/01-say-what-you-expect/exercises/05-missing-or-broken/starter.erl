-module(missing_or_broken).
-export([find/2]).

%% {ok, Value}, or missing. And what if the settings are damaged?
find(_Name, _Settings) -> ?___.
