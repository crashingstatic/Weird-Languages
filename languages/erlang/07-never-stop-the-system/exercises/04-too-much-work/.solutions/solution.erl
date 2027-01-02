-module(too_much_work).
-export([pipeline/2]).

%% A chain of processes, and each knows only the one before it. An item never moves because it's ready. It
%% moves because somebody has asked for it.
pipeline(Next, Stages) ->
    Source = spawn_link(fun() -> source(Next) end),
    Last = lists:foldl(fun(Work, Before) -> spawn_link(fun() -> stage(Work, Before) end) end, Source, Stages),
    collect(Last).

collect(Last) ->
    case ask(Last) of
        {item, Result} -> [Result | collect(Last)];
        done -> []
    end.

source(Next) ->
    case Next() of
        {item, Item} -> wait_until_asked({item, Item}), source(Next);
        done -> wait_until_asked(done)
    end.

%% It asks for an item and works on it *before* somebody wants the result. That's why they all have
%% something to do. But then it waits, and doesn't begin another one.
stage(Work, Before) ->
    case ask(Before) of
        {item, Item} -> wait_until_asked({item, Work(Item)}), stage(Work, Before);
        done -> wait_until_asked(done)
    end.

ask(Before) ->
    Before ! {next, self()},
    receive {Before, Answer} -> Answer end.

wait_until_asked(Answer) ->
    receive {next, After} -> After ! {self(), Answer} end.
