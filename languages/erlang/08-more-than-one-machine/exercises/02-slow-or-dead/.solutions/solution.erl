-module(slow_or_dead).
-export([about/1, replace/2]).

%% What do we know about this process? alive, dead or cant_tell
about(Pid) ->
    Ref = monitor(process, Pid),
    Pid ! {ping, self(), Ref},
    receive
        {pong, Ref} -> demonitor(Ref, [flush]), alive;
        {'DOWN', Ref, _, _, noconnection} -> cant_tell;
        {'DOWN', Ref, _, _, _} -> dead
    after 1000 ->
        demonitor(Ref, [flush]), cant_tell
    end.

%% There may only be one. If it's safe, start another one.
replace(Pid, Start) ->
    case about(Pid) of
        dead -> Start();
        _ -> Pid
    end.
