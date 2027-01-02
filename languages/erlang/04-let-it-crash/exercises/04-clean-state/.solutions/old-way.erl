-module(clean_state).
-export([new/1, ask/2, change/2]).

%% A process that never dies, because it catches every error and carries on.
new(Value) -> spawn(fun() -> loop(Value) end).

ask(Cell, Fun) -> request(Cell, {ask, Fun}).
change(Cell, Fun) -> request(Cell, {change, Fun}).

request(Cell, Request) ->
    Ref = make_ref(),
    Cell ! {self(), Ref, Request},
    receive {Ref, Answer} -> Answer end.

loop(Value) ->
    receive
        {From, Ref, Request} ->
            {Answer, New} = handle(Request, Value),
            From ! {Ref, Answer},
            loop(New)
    end.

%% If it goes wrong, keep the value that we had.
handle({ask, Fun}, Value) ->
    try Fun(Value) of
        Answer -> {{ok, Answer}, Value}
    catch
        _:Why -> logger:error("ask failed: ~p", [Why]), {crashed, Value}
    end;
handle({change, Fun}, Value) ->
    try Fun(Value) of
        New -> {ok, New}
    catch
        _:Why -> logger:error("change failed: ~p", [Why]), {crashed, Value}
    end.
