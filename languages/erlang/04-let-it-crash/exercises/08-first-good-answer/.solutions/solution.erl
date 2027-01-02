-module(first_good_answer).
-export([first/1]).

%% As in 07, one more process stands between the caller and the others.
first(Funs) ->
    Caller = self(),
    {Leader, Ref} = spawn_monitor(fun() -> exit({over, lead(Caller, Funs)}) end),
    receive
        {'DOWN', Ref, process, Leader, {over, Answer}} -> Answer
    end.

%% The links work in one direction only. The leader gets a crash as a message, and lives on. But when it
%% ends, the signal goes to everybody who's still asking.
lead(Caller, Funs) ->
    process_flag(trap_exit, true),
    CallerRef = monitor(process, Caller),
    Pids = [spawn_link(fun() -> exit({answer, Fun()}) end) || Fun <- Funs],
    wait(Pids, CallerRef).

wait([], _) -> nobody;
wait(Pids, CallerRef) ->
    receive
        {'EXIT', _, {answer, Value}} -> {ok, Value};
        {'EXIT', Pid, _} -> wait(lists:delete(Pid, Pids), CallerRef);
        {'DOWN', CallerRef, process, _, _} -> nobody
    end.
