-module(first_good_answer).
-export([first/1]).

%% Try one after the other, until one works.
first([]) -> nobody;
first([Fun | Funs]) ->
    try Fun() of
        Value -> {ok, Value}
    catch
        _:Why ->
            logger:warning("mirror failed: ~p", [Why]),
            first(Funs)
    end.
