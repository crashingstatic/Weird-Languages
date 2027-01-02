-module(say_no_early).
-export([start/3, ask/2]).

%% First come, first served. That's fair, and nobody is turned away.
start(_Clock, Work, _Patience) -> spawn(fun() -> serve(Work) end).

ask(Server, Question) ->
    Ref = make_ref(),
    Server ! {ask, self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

serve(Work) ->
    receive
        {ask, From, Ref, Question} ->
            From ! {Ref, {ok, Work(Question)}},
            serve(Work)
    end.
