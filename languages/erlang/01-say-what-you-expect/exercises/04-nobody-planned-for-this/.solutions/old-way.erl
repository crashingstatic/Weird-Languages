-module(nobody_planned_for_this).
-export([balance/1]).

%% One bad entry shouldn't take the whole program down, so leave it out, and write it into the log.
balance(Entries) -> balance(Entries, 0).

balance([{in, N} | Rest], Sum) -> balance(Rest, Sum + N);
balance([{out, N} | Rest], Sum) -> balance(Rest, Sum - N);
balance([Other | Rest], Sum) -> logger:warning("unknown entry: ~p", [Other]), balance(Rest, Sum);
balance([], Sum) -> Sum.
