-module(back_to_before).
-export([start/2, ask/2]).

%% A new server: a process. Handle(Question, State) is {Answer, NewState}, or it crashes.
start(_State, _Handle) -> ?___.

%% The answer. If Handle crashes, this crashes for the same reason.
ask(_Server, _Question) -> ?___.
