-module(say_no_early).
-export([start/3, ask/2]).

%% A new help desk. Work(Question) is the answer, and takes about a second. Whoever asks waits for Patience
%% milliseconds at most.
start(_Clock, _Work, _Patience) -> ?___.

%% {ok, Answer}, or busy.
ask(_Desk, _Question) -> ?___.
