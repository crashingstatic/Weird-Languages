-module(all_at_once).
-export([all/1]).

%% Two rounds: first start everybody, and then wait for each, in the order of the list.
all(Funs) ->
    Refs = [start(Fun) || Fun <- Funs],
    [receive {Ref, Result} -> Result end || Ref <- Refs].

start(Fun) ->
    Me = self(),
    Ref = make_ref(),
    spawn(fun() -> Me ! {Ref, Fun()} end),
    Ref.
