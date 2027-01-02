-module(say_no_early).
-export([start/3, ask/2]).

start(Clock, Work, Patience) -> {spawn(fun() -> serve(Clock, Work, Patience, 0) end), Clock}.

%% The server may be busy when this arrives, and can't say later how old it is. So the question brings its
%% time along.
ask({Server, Clock}, Question) ->
    Ref = make_ref(),
    Server ! {ask, self(), Ref, clock:now(Clock), Question},
    receive {Ref, Answer} -> Answer end.

%% Before it begins, it asks whether anybody will hear the answer. That's when the work is done, and not
%% now. The last one took Took milliseconds, and that's a good guess for the next one.
serve(Clock, Work, Patience, Took) ->
    receive
        {ask, From, Ref, Since, Question} ->
            Now = clock:now(Clock),
            case Now - Since + Took =< Patience of
                true ->
                    From ! {Ref, {ok, Work(Question)}},
                    serve(Clock, Work, Patience, clock:now(Clock) - Now);
                false ->
                    From ! {Ref, busy},
                    serve(Clock, Work, Patience, Took)
            end
    end.
