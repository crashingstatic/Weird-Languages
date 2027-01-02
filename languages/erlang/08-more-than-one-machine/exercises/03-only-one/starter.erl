-module(only_one).
-export([start/2]).

%% Runs Work() in a new process, unless a process with this name exists already, here or elsewhere.
start(Name, Work) ->
    Me = self(),
    Pid = spawn(fun() ->
        case ?___ of
            yes -> ?___, Work();
            no -> ?___
        end
    end),
    receive {Pid, Answer} -> Answer end.
