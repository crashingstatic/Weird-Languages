-module(last_words).
-export([run/1]).

%% Runs Fun in a process of its own: {ok, Value}, or {crashed, Why}. Replace each ?___.
run(Fun) ->
    {Pid, Ref} = spawn_monitor(fun() -> ?___ end),
    receive {'DOWN', Ref, process, Pid, Reason} -> meaning(Reason) end.

%% Only a clause in the right place is safe from nasty values.
meaning(?___) -> {ok, Value};
meaning({Why, Stack}) when is_list(Stack) -> {crashed, Why};
meaning(Why) -> {crashed, Why}.
