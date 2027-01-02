-module(the_long_report).
-export([start/1, sell/2, report/1]).

%% One process owns the list, and answers every question about it, one after the other.
start(Report) -> spawn(fun() -> loop(Report, []) end).

loop(Report, Items) ->
    receive
        {Who, {sell, Item}} ->
            Who ! {self(), length(Items) + 1},
            loop(Report, [Item | Items]);
        {Who, report} ->
            Who ! {self(), Report(lists:reverse(Items))},
            loop(Report, Items)
    end.

ask(Shop, Question) ->
    Shop ! {self(), Question},
    receive {Shop, Answer} -> Answer end.

sell(Shop, Item) -> ask(Shop, {sell, Item}).
report(Shop) -> ask(Shop, report).
