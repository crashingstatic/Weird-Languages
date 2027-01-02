-module(death_notice).
-export([start/2, ask/2]).

start(State, Handle) -> spawn(fun() -> loop(State, Handle) end).

loop(State, Handle) ->
    receive
        {Who, Ref, Question} ->
            {Answer, NewState} = Handle(Question, State),
            Who ! {Ref, Answer},
            loop(NewState, Handle)
    end.

%% Nobody waits forever. If there's no answer within a few seconds, the server is probably dead.
ask(Server, Question) ->
    Ref = make_ref(),
    Server ! {self(), Ref, Question},
    receive
        {Ref, Answer} -> {ok, Answer}
    after 3000 ->
        {died, timeout}
    end.
