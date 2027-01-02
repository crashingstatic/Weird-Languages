-module(clean_state).
-export([new/1, ask/2, change/2]).

%% A new cell with this value: the pid of a process.
new(_Value) -> ?___.

%% {ok, Fun(Value)}, or crashed. The value stays as it is.
ask(_Cell, _Fun) -> ?___.

%% Puts Fun(Value) in the place of the value: ok, or crashed.
change(_Cell, _Fun) -> ?___.
