-module(stop_anything).
-export([run/2]).

%% Like a future: start it, wait for the result, and give up waiting when time is up.
run(Fun, Ms) ->
    Me = self(),
    Ref = make_ref(),
    Pid = spawn(fun() -> Me ! {Ref, attempt(Fun)} end),
    receive
        {Ref, Result} -> Result
    after Ms ->
        cancel(Pid),
        too_long
    end.

attempt(Fun) ->
    try Fun() of
        Value -> {ok, Value}
    catch
        _:Why -> {crashed, Why}
    end.

%% Ask it to stop. It should look at its mailbox from time to time.
cancel(Pid) -> Pid ! please_stop.
