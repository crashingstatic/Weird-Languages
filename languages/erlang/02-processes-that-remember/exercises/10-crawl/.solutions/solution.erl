-module(crawl).
-export([crawl/3]).

%% crawl(Work, Items, N): the results of all items, and of all items that came out of them.
%% Up to N are worked on at the same time. Work(Item) is {Result, MoreItems}.
crawl(Work, Items, N) -> crawl(Work, Items, N, 0, []).

%% Busy is how many processes haven't reported yet. Only this function gives out work, and every report
%% comes back to it. So it knows without asking anyone.
crawl(_, [], _, 0, Results) -> Results;
crawl(Work, [Item | Items], N, Busy, Results) when Busy < N ->
    Me = self(),
    spawn(fun() -> Me ! {crawled, Work(Item)} end),
    crawl(Work, Items, N, Busy + 1, Results);
crawl(Work, Items, N, Busy, Results) ->
    receive
        {crawled, {Result, More}} -> crawl(Work, More ++ Items, N, Busy - 1, [Result | Results])
    end.
