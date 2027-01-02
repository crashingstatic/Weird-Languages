-module(the_long_report).
-export([start/1, sell/2, report/1]).

%% A new shop: a process. Report is a function of a list of items, and may take long.
start(Report) -> spawn(fun() -> loop(Report, []) end).

sell(Shop, Item) ->
    Shop ! {sell, self(), Item},
    receive {receipt, Number} -> Number end.

report(Shop) ->
    Shop ! {report, self()},
    receive {report, Report} -> Report end.

%% Items has what was sold, newest first. Whoever makes a report gets the list as it is now. Nothing that
%% the shop does later can change it.
loop(Report, Items) ->
    receive
        {sell, Who, Item} ->
            Who ! {receipt, length(Items) + 1},
            loop(Report, [Item | Items]);
        {report, Who} ->
            spawn(fun() -> Who ! {report, Report(lists:reverse(Items))} end),
            loop(Report, Items)
    end.
