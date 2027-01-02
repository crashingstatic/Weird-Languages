-module(crawl).
-export([crawl/3]).

%% A queue that all workers share. A worker takes items until there are none left, and then returns what it
%% has found.
crawl(Work, Items, N) ->
    Me = self(),
    Queue = spawn(fun() -> queue(Items) end),
    Workers = [spawn(fun() -> Me ! {self(), worker(Work, Queue, [])} end) || _ <- lists:seq(1, N)],
    Results = [receive {Worker, Found} -> Found end || Worker <- Workers],
    Queue ! stop,
    lists:append(Results).

queue(Items) ->
    receive
        {Who, next} when Items =:= [] -> Who ! {self(), empty}, queue([]);
        {Who, next} -> Who ! {self(), {item, hd(Items)}}, queue(tl(Items));
        {Who, {more, More}} -> Who ! {self(), ok}, queue(More ++ Items);
        stop -> ok
    end.

ask(Queue, Question) ->
    Queue ! {self(), Question},
    receive {Queue, Answer} -> Answer end.

worker(Work, Queue, Results) ->
    case ask(Queue, next) of
        {item, Item} ->
            {Result, More} = Work(Item),
            ok = ask(Queue, {more, More}),
            worker(Work, Queue, [Result | Results]);
        empty -> Results
    end.
