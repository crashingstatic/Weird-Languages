-module(all_or_nothing).
-export([run/2]).

%% The accounts, after all batches that were possible.
run([Batch | Rest], Accounts) -> run(Rest, batch(Batch, Accounts, Accounts));
run([], Accounts) -> Accounts.

%% Before is how it was when the batch began. It can't change, so going back means returning it.
batch([{From, To, N} | Rest], Now, Before) when map_get(From, Now) >= N, is_map_key(To, Now) ->
    Paid = Now#{From := map_get(From, Now) - N},
    batch(Rest, Paid#{To := map_get(To, Paid) + N}, Before);
batch([_ | _], _, Before) -> Before;
batch([], Now, _) -> Now.
