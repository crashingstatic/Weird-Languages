-module(last_words).
-export([run/1]).

%% Runs Fun in a process of its own: {ok, Value}, or {crashed, Why}.
run(Fun) ->
    {Pid, Ref} = spawn_monitor(fun() -> exit({result, Fun()}) end),
    receive {'DOWN', Ref, process, Pid, Reason} -> meaning(Reason) end.

%% The value may be anything, also something that looks like a crash. So it's in a wrapper.
meaning({result, Value}) -> {ok, Value};
meaning({Why, Stack}) when is_list(Stack) -> {crashed, Why};
meaning(Why) -> {crashed, Why}.
