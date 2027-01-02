-module(test).
-export([questions/0]).
-import(urgent_first, [start/1, add/2, urgent/2, stop/1]).
-import(lab, [gate/0, open/1, wait/1, wait_until/1, gone/1]).

questions() -> [
    {"Three jobs, and then it's stopped",
     fun() -> W = start(printer()), [add(W, Job) || Job <- [a, b, c]], Done = printed(3), {Done, stop(W)} end,
     {[a, b, c], []}},
    {"Nothing to do for a while, and then an urgent job",
     fun() ->
         W = start(printer()),
         add(W, a), timer:sleep(100), urgent(W, b),
         {printed(2), stop(W)}
     end, {[a, b], []}},
    {"The worker is busy, and 10,000 jobs are waiting. Then somebody presses stop",
     fun() ->
         G = gate(),
         W = busy_worker(G),
         [add(W, N) || N <- lists:seq(1, 10000)],
         Stop = meanwhile(W, fun() -> stop(W) end),
         open(G),
         Left = result(Stop),
         {length(Left), printed()}
     end, {10000, [the_first]}},
    {"The worker is busy, and three ordinary jobs are waiting. Then two urgent ones come",
     fun() ->
         G = gate(),
         W = busy_worker(G),
         [add(W, N) || N <- [1, 2, 3]], urgent(W, now), urgent(W, now_too),
         open(G),
         printed(6)
     end, [the_first, now, now_too, 1, 2, 3]},
    {"The same, but then it's stopped. What's left?",
     fun() ->
         G = gate(),
         W = busy_worker(G),
         add(W, 1), urgent(W, now), add(W, 2), urgent(W, now_too), add(W, 3),
         Stop = meanwhile(W, fun() -> stop(W) end),
         open(G),
         {result(Stop), printed()}
     end, {[now, now_too, 1, 2, 3], [the_first]}},
    {"Stopped while it had nothing to do", fun() -> W = start(printer()), {stop(W), gone(W)} end, {[], true}}
].

%% A printer that tells us what it prints.
printer() -> Me = self(), fun(Job) -> Me ! {printed, Job} end.

%% What has been printed so far, and what the next N jobs are that will be.
printed() -> receive {printed, Job} -> [Job | printed()] after 0 -> [] end.
printed(N) -> [receive {printed, Job} -> Job end || _ <- lists:seq(1, N)].

%% A worker that's in the middle of its first job, and isn't done with that before the gate opens.
busy_worker(Gate) ->
    Me = self(),
    Worker = start(fun(Job) -> Me ! {printed, Job}, Me ! {busy, Job}, wait(Gate) end),
    add(Worker, the_first),
    receive {busy, the_first} -> Worker end.

%% Runs Fun in another process, and returns as soon as that one has sent something to Worker.
meanwhile(Worker, Fun) ->
    Me = self(),
    Before = waiting(Worker),
    Pid = spawn(fun() -> Me ! {result, self(), Fun()} end),
    wait_until(fun() -> waiting(Worker) > Before end),
    Pid.
waiting(Pid) -> {message_queue_len, N} = process_info(Pid, message_queue_len), N.

result(Pid) -> receive {result, Pid, Result} -> Result end.
