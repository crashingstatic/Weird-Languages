-module(who_did_it).
-export([culprits/1]).

%% Which functions set a price to 0 while Fun runs? Each one once.
culprits(Fun) ->
    Session = trace:session_create(who_did_it, self(), []),
    trace:process(Session, all, true, [call]),
    trace:function(Session, {shop_prices, set, 2}, [{['_', 0], [], [{message, {caller}}]}], []),
    Fun(),
    %% When this message is here, all the earlier ones are here, too.
    Ref = trace:delivered(Session, all),
    receive {trace_delivered, all, Ref} -> ok end,
    trace:session_destroy(Session),
    lists:usort(callers()).

callers() ->
    receive {trace, _, call, _, Caller} -> [Caller | callers()]
    after 0 -> []
    end.
