-module(everyone_goes).
-export([all/2]).

%% Start a task for each item, and collect the results as they come. At the first error, return it.
all(Fun, Items) ->
    Tasks = [spawn_monitor(fun() -> exit({result, Fun(Item)}) end) || Item <- Items],
    collect([Ref || {_, Ref} <- Tasks], length(Tasks), #{}).

collect(Refs, 0, Results) -> {ok, [maps:get(Ref, Results) || Ref <- Refs]};
collect(Refs, Left, Results) ->
    receive
        {'DOWN', Ref, process, _, {result, Result}} -> collect(Refs, Left - 1, Results#{Ref => Result});
        {'DOWN', _, process, _, Reason} ->
            [demonitor(Ref, [flush]) || Ref <- Refs],
            {failed, why(Reason)}
    end.

why({Why, Stack}) when is_list(Stack) -> Why;
why(Why) -> Why.
