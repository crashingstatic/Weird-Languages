-module(stop_anything).
-export([run/2]).

%% Runs Fun for at most Ms milliseconds: {ok, Value}, {crashed, Why}, or too_long.
run(Fun, Ms) ->
    {Pid, Ref} = spawn_monitor(fun() -> exit({result, Fun()}) end),
    receive
        {'DOWN', Ref, process, Pid, Reason} -> meaning(Reason)
    after Ms ->
        %% `kill` can't be caught. And there's always one last message, which also says that it's over.
        exit(Pid, kill),
        receive {'DOWN', Ref, process, Pid, _} -> too_long end
    end.

meaning({result, Value}) -> {ok, Value};
meaning({Why, Stack}) when is_list(Stack) -> {crashed, Why};
meaning(Why) -> {crashed, Why}.
