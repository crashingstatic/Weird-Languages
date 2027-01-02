-module(everyone_goes).
-export([all/2]).

%% Runs Fun for each item at the same time: {ok, Results} in the order of the items, or {failed, Why}.
%% There's one more process, the leader. The ten are linked to it, and the caller isn't.
all(Fun, Items) ->
    Caller = self(),
    {Leader, Ref} = spawn_monitor(fun() -> exit({results, lead(Caller, Fun, Items)}) end),
    receive
        {'DOWN', Ref, process, Leader, {results, Results}} -> {ok, Results};
        {'DOWN', Ref, process, Leader, {Why, Stack}} when is_list(Stack) -> {failed, Why};
        {'DOWN', Ref, process, Leader, Why} -> {failed, Why}
    end.

%% It doesn't care about crashes. If one of the ten crashes, the link ends the leader, and that ends all
%% the others. But it does watch the caller.
lead(Caller, Fun, Items) ->
    CallerRef = monitor(process, Caller),
    Leader = self(),
    Pids = [spawn_link(fun() -> Leader ! {self(), Fun(Item)} end) || Item <- Items],
    [receive
         {Pid, Result} -> Result;
         {'DOWN', CallerRef, process, Caller, _} -> exit(nobody_wants_it)
     end || Pid <- Pids].
