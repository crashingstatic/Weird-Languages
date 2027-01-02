-module(slow_or_dead).
-export([about/1, replace/2]).

%% What do we know about this process? alive, dead or cant_tell
about(Pid) ->
    Ref = monitor(process, Pid),
    Pid ! {ping, self(), Ref},
    receive
        {pong, Ref} -> demonitor(Ref, [flush]), alive;
        {'DOWN', Ref, _, _, ?___} -> ?___;
        {'DOWN', Ref, _, _, _} -> ?___
    after 1000 ->
        demonitor(Ref, [flush]), ?___
    end.

%% There may only be one. If it's safe, start another one.
replace(Pid, Start) ->
    case about(Pid) of
        ?___ -> Start();
        _ -> Pid
    end.
