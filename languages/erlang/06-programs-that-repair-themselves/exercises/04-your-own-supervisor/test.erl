-module(test).
-export([questions/0]).
-import(your_own_supervisor, [start/2, children/1, stop/1]).
-import(lab, [calm/0, gone/1, within/2]).

questions() -> [
    {"Ann and Bob begin",
     fun() -> C = clock:start(), start(C, [worker(ann), worker(bob)]), calm(), begun() end, [ann, bob]},
    {"Ann crashes. Who begins again, and when?",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann), worker(bob)]), calm(), begun(),
         pid(ann, S) ! crash,
         passes(C, 999), Before = begun(),
         passes(C, 1), {Before, begun()}
     end, {[], [ann]}},
    {"Ann is done, and ends normally",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann), worker(bob)]), calm(), begun(),
         pid(ann, S) ! stop,
         passes(C, 1000), begun()
     end, [ann]},
    {"Ann is killed",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann), worker(bob)]), calm(), begun(),
         exit(pid(ann, S), kill),
         passes(C, 1000), begun()
     end, [ann]},
    {"Ann is killed, and half a second later, Bob. Who's back after one second, and who after 1.5?",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann), worker(bob)]), calm(), begun(),
         exit(pid(ann, S), kill), passes(C, 500),
         exit(pid(bob, S), kill), passes(C, 500), First = begun(),
         passes(C, 500), {First, begun()}
     end, {[ann], [bob]}},
    {"Ann is killed every second, ten times",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann)]), calm(), begun(),
         [begin exit(pid(ann, S), kill), passes(C, 1000) end || _ <- lists:seq(1, 10)],
         length(begun())
     end, 10},
    {"Who's running while Ann is gone, and who after that?",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann), worker(bob)]), calm(),
         exit(pid(ann, S), kill), calm(), During = names(S),
         passes(C, 1000), {During, names(S)}
     end, {[bob], [ann, bob]}},
    {"Stopped while Ann is gone. Bob won't go if he's just asked to. Who's left, and who begins later?",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann), stubborn_worker(bob)]), calm(), begun(),
         Bob = pid(bob, S),
         exit(pid(ann, S), kill), calm(),
         stop(S), There = [X || X <- [Bob, S], not gone(X)],
         passes(C, 10000), {There, begun()}
     end, {[], []}},
    {"The supervisor is killed while Ann is gone",
     fun() ->
         C = clock:start(),
         S = start(C, [worker(ann), worker(bob)]), calm(), begun(),
         Bob = pid(bob, S),
         exit(pid(ann, S), kill), calm(),
         exit(S, kill), There = [X || X <- [Bob, S], not gone(X)],
         passes(C, 10000), {There, begun()}
     end, {[], []}}
].

%% A worker that tells us when it begins, and then waits until it's told how to end.
worker(Name) ->
    Me = self(),
    {Name, fun() -> Me ! {begun, Name}, receive crash -> error(a_bug); stop -> stopped end end}.
stubborn_worker(Name) ->
    {Name, Fun} = worker(Name),
    {Name, fun() -> process_flag(trap_exit, true), Fun() end}.

%% Who has begun since the last time we asked, in alphabetical order.
begun() -> lists:sort(all_begun()).
all_begun() -> receive {begun, Name} -> [Name | all_begun()] after 0 -> [] end.

pid(Name, Supervisor) -> {Name, Pid} = lists:keyfind(Name, 1, running(Supervisor)), Pid.
names(Supervisor) -> lists:sort([Name || {Name, _} <- running(Supervisor)]).
running(Supervisor) -> [_ | _] = within(1000, fun() -> children(Supervisor) end).

%% Lets time pass, but not before everybody has done what they had to do.
passes(Clock, Ms) -> calm(), clock:pass(Clock, Ms), calm().
