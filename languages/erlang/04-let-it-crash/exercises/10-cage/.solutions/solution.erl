-module(cage).
-export([run/2]).

%% Runs Fun with limits. A guard watches it, in a process of its own. So the caller waits for a single
%% message, and if the caller is killed, there's still somebody who can clean up.
run(Fun, #{time := Ms, memory := Bytes}) ->
    Caller = self(),
    {Guard, Ref} = spawn_monitor(fun() -> exit({over, guard(Caller, Fun, Ms, Bytes)}) end),
    receive
        {'DOWN', Ref, process, Guard, {over, Outcome}} -> Outcome
    end.

%% A process gets its group leader from whoever starts it. The guard makes itself the leader, and so it
%% finds all of them again, however far down they are.
guard(Caller, Fun, Ms, Bytes) ->
    Leader = group_leader(),
    group_leader(self(), self()),
    CallerRef = monitor(process, Caller),
    Timer = erlang:start_timer(Ms, self(), none),
    {_, Ref} = spawn_opt(fun() -> inside(Fun) end, [monitor, {max_heap_size, limit(Bytes)}]),
    Outcome = watch(Ref, CallerRef, Timer, Leader),
    sweep([self()]),
    Outcome.

%% The limit is in words. Long binaries are kept outside of the process, and count only if we say so.
limit(Bytes) ->
    Words = Bytes div erlang:system_info(wordsize),
    #{size => Words, kill => true, error_logger => false, include_shared_binaries => true}.

inside(Fun) ->
    try Fun() of
        Value -> exit({caged, {ok, Value}})
    catch
        _:Reason:Stack -> exit({caged, {crashed, {Reason, Stack}}})
    end.

watch(Ref, CallerRef, Timer, Leader) ->
    receive
        {'DOWN', Ref, process, _, {caged, Outcome}} -> Outcome;
        {'DOWN', Ref, process, _, killed} -> too_big;
        {'DOWN', Ref, process, _, {Reason, Stack}} when is_list(Stack) -> {crashed, {Reason, Stack}};
        {'DOWN', Ref, process, _, Reason} -> {crashed, {Reason, []}};
        {'DOWN', CallerRef, process, _, _} -> nobody_is_waiting;
        {timeout, Timer, none} -> too_long;
        {io_request, _, _, _} = Request ->
            %% A group leader also prints for its group, so this goes to the real one.
            Leader ! Request,
            watch(Ref, CallerRef, Timer, Leader)
    end.

%% Kills everyone who has one of these leaders, until there's nobody left. Each of those may be a leader
%% too, if there was a cage in the cage. And whoever ends just now may have started another one before.
sweep(Leaders) ->
    Found = [{Pid, process_info(Pid, group_leader)} || Pid <- processes(), Pid =/= self()],
    Left = [Pid || {Pid, {group_leader, Leader}} <- Found, lists:member(Leader, Leaders)],
    Ending = [Pid || {Pid, undefined} <- Found],
    [exit(Pid, kill) || Pid <- Left],
    case Left ++ Ending of
        [] -> ok;
        _ -> sweep(Left ++ Leaders)
    end.
