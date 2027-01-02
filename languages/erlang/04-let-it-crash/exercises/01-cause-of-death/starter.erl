-module(cause_of_death).
-export([fate/2]).

%% What became of this process? Replace each ?___.
fate(Pid, Ms) ->
    Ref = monitor(process, Pid),
    receive
        {'DOWN', Ref, process, Pid, Reason} -> in_words(Reason)
    after Ms ->
        never_mind(Ref),
        at_work
    end.

in_words(?___) -> done;
in_words(?___) -> killed;
in_words(?___) -> already_gone;
in_words(?___) -> {crashed, What}.

%% Whatever happens to it from now on, we don't want to know.
never_mind(Ref) -> ?___.
