-module(cause_of_death).
-export([fate/2]).

%% What became of this process?
fate(Pid, Ms) ->
    Ref = monitor(process, Pid),
    receive
        {'DOWN', Ref, process, Pid, Reason} -> in_words(Reason)
    after Ms ->
        never_mind(Ref),
        at_work
    end.

in_words(normal) -> done;
in_words(killed) -> killed;
in_words(noproc) -> already_gone;
in_words({What, _Stack}) -> {crashed, What}.

%% Whatever happens to it from now on, we don't want to know. It may have ended a moment ago, so that the
%% message is already here. `flush` throws it away.
never_mind(Ref) -> demonitor(Ref, [flush]).
