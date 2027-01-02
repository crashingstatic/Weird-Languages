-module(cage).
-export([run/2]).

%% One process for Fun, with a limit for its memory. When time is up, it's killed.
run(Fun, #{time := Ms, memory := Bytes}) ->
    Words = Bytes div erlang:system_info(wordsize),
    Limit = #{size => Words, kill => true, error_logger => false, include_shared_binaries => true},
    {Pid, Ref} = spawn_opt(fun() -> report(Fun) end, [monitor, {max_heap_size, Limit}]),
    receive
        {'DOWN', Ref, process, Pid, {caged, Outcome}} -> Outcome;
        {'DOWN', Ref, process, Pid, killed} -> too_big;
        {'DOWN', Ref, process, Pid, Reason} -> {crashed, {Reason, []}}
    after Ms ->
        exit(Pid, kill),
        receive {'DOWN', Ref, process, Pid, _} -> too_long end
    end.

report(Fun) ->
    try Fun() of
        Value -> exit({caged, {ok, Value}})
    catch
        _:Reason:Stack -> exit({caged, {crashed, {Reason, Stack}}})
    end.
