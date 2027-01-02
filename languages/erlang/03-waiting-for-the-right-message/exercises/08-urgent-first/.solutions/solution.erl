-module(urgent_first).
-export([start/1, add/2, urgent/2, stop/1]).

start(Work) -> spawn(fun() -> worker(Work) end).

add(Worker, Job) -> Worker ! {ordinary, Job}, ok.
urgent(Worker, Job) -> Worker ! {urgent, Job}, ok.
stop(Worker) ->
    Ref = make_ref(),
    Worker ! {stop, self(), Ref},
    receive {Ref, Jobs} -> Jobs end.

%% There's no queue here. The mailbox is the queue, and the worker takes what it wants.
worker(Work) ->
    case most_important() of
        {stop, From, Ref} -> From ! {Ref, left_over()};
        {_, Job} -> Work(Job), worker(Work)
    end.

%% Is there a stop? If not, is there something urgent? If not, whatever comes first, and now it can wait.
most_important() ->
    receive {stop, _, _} = Stop -> Stop
    after 0 ->
        receive {urgent, _} = Urgent -> Urgent
        after 0 ->
            receive Any -> Any end
        end
    end.

left_over() ->
    receive {urgent, Job} -> [Job | left_over()]
    after 0 ->
        receive {ordinary, Job} -> [Job | left_over()]
        after 0 -> []
        end
    end.
