-module(all_or_nothing).
-export([run/2]).

%% Nobody wants to undo half a batch. So first check all of it, and only then do it.
run([Batch | Rest], Accounts) ->
    case lists:all(fun(Payment) -> possible(Payment, Accounts) end, Batch) of
        true -> run(Rest, lists:foldl(fun pay/2, Accounts, Batch));
        false -> run(Rest, Accounts)
    end;
run([], Accounts) -> Accounts.

possible({From, To, N}, Accounts) ->
    is_map_key(To, Accounts) andalso maps:get(From, Accounts, 0) >= N.

pay({From, To, N}, Accounts) ->
    Paid = Accounts#{From := map_get(From, Accounts) - N},
    Paid#{To := map_get(To, Paid) + N}.
