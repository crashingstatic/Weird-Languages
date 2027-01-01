-module(missing_or_broken).
-export([find/2]).

%% Whatever goes wrong, the caller gets a clear answer.
find(Name, Settings) ->
    try
        {Name, Value} = lists:keyfind(Name, 1, Settings),
        {ok, Value}
    catch
        _:_ -> missing
    end.
