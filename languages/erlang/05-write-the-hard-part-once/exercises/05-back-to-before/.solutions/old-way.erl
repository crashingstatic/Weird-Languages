-module(back_to_before).
-export([start/2, ask/2]).

%% The general half can't know what an error means. So whoever writes Handle catches the errors that they
%% expect, and returns a useful answer. Anything else is a bug, and the caller hears about it.
start(State, Handle) -> spawn(fun() -> loop(State, Handle) end).

loop(State, Handle) ->
    receive
        {Who, Ref, Question} ->
            {Answer, NewState} = Handle(Question, State),
            Who ! {Ref, Answer},
            loop(NewState, Handle)
    end.

ask(Server, Question) ->
    Ref = monitor(process, Server),
    Server ! {self(), Ref, Question},
    receive
        {Ref, Answer} -> demonitor(Ref, [flush]), Answer;
        {'DOWN', Ref, _, _, {Reason, [_ | _]}} -> error(Reason);
        {'DOWN', Ref, _, _, Why} -> exit(Why)
    end.
