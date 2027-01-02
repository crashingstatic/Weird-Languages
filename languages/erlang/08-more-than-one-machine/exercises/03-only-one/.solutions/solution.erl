-module(only_one).
-export([start/2]).

%% Runs Work() in a new process, unless a process with this name exists already, here or elsewhere.
start(Name, Work) ->
    Me = self(),
    Pid = spawn(fun() ->
        case global:register_name(Name, self()) of
            yes -> Me ! {self(), {started, self()}}, Work();
            no -> Me ! {self(), {already, global:whereis_name(Name)}}
        end
    end),
    receive {Pid, Answer} -> Answer end.
