-module(death_notice).
-export([start/2, ask/2]).

%% A new server: a process. Handle(Question, State) is {Answer, NewState}.
start(_State, _Handle) -> ?___.

%% {ok, Answer}, or {died, Why} if the server can't answer any more.
ask(_Server, _Question) -> ?___.
