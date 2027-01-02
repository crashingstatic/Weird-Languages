-module(swap_the_rules).
-export([start/2, ask/2, swap/3]).

%% A new server: a process. Handle(Question, State) is {Answer, NewState}.
start(_State, _Handle) -> ?___.

%% The answer, or a crash.
ask(_Server, _Question) -> ?___.

%% From now on, the server follows Handle, and begins with the state Convert(State). Returns its pid.
swap(_Server, _Handle, _Convert) -> ?___.
