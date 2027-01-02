-module(clean_state).
-export([new/1, ask/2, change/2]).

%% Two processes. The owner has the value, and may crash. The keeper has the address that everybody knows,
%% and nothing that could be wrong: only the first value.
new(Value) ->
    spawn(fun() ->
        process_flag(trap_exit, true),
        keep(Value, start_owner(Value))
    end).

ask(Keeper, Fun) -> request(Keeper, {ask, Fun}).
change(Keeper, Fun) -> request(Keeper, {change, Fun}).

request(Keeper, Request) ->
    Ref = make_ref(),
    Keeper ! {self(), Ref, Request},
    receive {Ref, Answer} -> Answer end.

%% It's a link, and not a monitor, so that the owner also goes if the keeper does.
start_owner(Value) -> spawn_link(fun() -> own(Value) end).

keep(First, Owner) ->
    receive
        {'EXIT', Owner, _Why} -> keep(First, start_owner(First));
        {From, Ref, Request} ->
            Owner ! {self(), Request},
            receive
                {Owner, Answer} -> From ! {Ref, Answer}, keep(First, Owner);
                {'EXIT', Owner, _Why} -> From ! {Ref, crashed}, keep(First, start_owner(First))
            end
    end.

%% It catches nothing. If something's wrong, this process is the last place to find out what to do.
own(Value) ->
    receive
        {Keeper, {ask, Fun}} ->
            Keeper ! {self(), {ok, Fun(Value)}},
            own(Value);
        {Keeper, {change, Fun}} ->
            New = Fun(Value),
            Keeper ! {self(), ok},
            own(New)
    end.
