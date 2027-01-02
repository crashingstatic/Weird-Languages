-module(all_at_once).
-export([all/1]).

%% A pool with one worker for each core. Each takes the next function when it's done with the last one.
%% More workers than cores would only get in each other's way.
all(Funs) ->
    Me = self(),
    Queue = spawn(fun() -> hand_out(lists:enumerate(Funs)) end),
    [spawn(fun() -> worker(Queue, Me) end) || _ <- lists:seq(1, erlang:system_info(schedulers_online))],
    Numbered = [receive {result, Queue, N, Result} -> {N, Result} end || _ <- Funs],
    [Result || {_, Result} <- lists:sort(Numbered)].

hand_out([]) -> done;
hand_out([Job | Jobs]) -> receive {next, Worker} -> Worker ! {job, Job}, hand_out(Jobs) end.

worker(Queue, Caller) ->
    Queue ! {next, self()},
    receive {job, {N, Fun}} -> Caller ! {result, Queue, N, Fun()} end,
    worker(Queue, Caller).
