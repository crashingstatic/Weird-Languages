-module(death_notice).
-export([start/2, ask/2]).

%% A new server: a process. Handle(Question, State) is {Answer, NewState}.
start(State, Handle) -> spawn(fun() -> loop(State, Handle) end).

loop(State, Handle) ->
    receive
        {Who, Ref, Question} ->
            {Answer, NewState} = Handle(Question, State),
            Who ! {Ref, {ok, Answer}},
            loop(NewState, Handle)
    end.

%% We wait for one of two messages, and one of them always comes. The reference is good for both.
ask(Server, Question) ->
    Ref = monitor(process, Server),
    Server ! {self(), Ref, Question},
    receive
        {Ref, Answer} -> demonitor(Ref, [flush]), Answer;
        {'DOWN', Ref, _, _, Why} -> {died, Why}
    end.
