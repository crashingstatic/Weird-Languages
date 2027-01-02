-module(urgent_first).
-export([start/1, add/2, urgent/2, stop/1]).

%% One message after the other, in the order in which they come, like an agent in Clojure or an actor in
%% Akka. The worker has a queue for each kind of job, and prefers the urgent ones.
start(Work) -> spawn(fun() -> worker(Work, [], []) end).

add(Worker, Job) -> Worker ! {ordinary, Job}, ok.
urgent(Worker, Job) -> Worker ! {urgent, Job}, ok.
stop(Worker) ->
    Ref = make_ref(),
    Worker ! {stop, self(), Ref},
    receive {Ref, Jobs} -> Jobs end.

worker(Work, Urgent, Ordinary) ->
    receive
        {urgent, Job} -> do_one(Work, Urgent ++ [Job], Ordinary);
        {ordinary, Job} -> do_one(Work, Urgent, Ordinary ++ [Job]);
        {stop, From, Ref} -> From ! {Ref, Urgent ++ Ordinary}
    end.

do_one(Work, [Job | Urgent], Ordinary) -> Work(Job), worker(Work, Urgent, Ordinary);
do_one(Work, [], [Job | Ordinary]) -> Work(Job), worker(Work, [], Ordinary).
