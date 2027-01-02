-module(nobody_planned_for_this).
-export([balance/1]).

%% What's in the account after all of its entries.
balance(Entries) -> balance(Entries, 0).

balance([{in, N} | Rest], Sum) when N > 0 -> balance(Rest, Sum + N);
balance([{out, N} | Rest], Sum) when N > 0 -> balance(Rest, Sum - N);
balance([], Sum) -> Sum.
