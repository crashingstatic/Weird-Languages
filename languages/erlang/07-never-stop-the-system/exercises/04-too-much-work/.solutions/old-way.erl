-module(too_much_work).
-export([pipeline/2]).

%% A chain of processes. Each does its work, and hands the result to the next one.
pipeline(Next, Stages) ->
    Me = self(),
    First = lists:foldr(fun(Work, After) -> spawn_link(fun() -> stage(Work, After) end) end, Me, Stages),
    spawn_link(fun() -> source(Next, First) end),
    collect().

source(Next, First) ->
    Item = Next(),
    First ! Item,
    case Item of
        done -> ok;
        _ -> source(Next, First)
    end.

stage(Work, After) ->
    receive
        {item, Item} -> After ! {item, Work(Item)}, stage(Work, After);
        done -> After ! done
    end.

collect() ->
    receive
        {item, Result} -> [Result | collect()];
        done -> []
    end.
