-module(back_to_before).
-export([start/2, ask/2]).

%% A new server: a process. Handle(Question, State) is {Answer, NewState}, or it crashes.
start(State, Handle) -> spawn(fun() -> loop(State, Handle) end).

%% State is still there when Handle has crashed, because nobody can have changed it. The loop goes on
%% after the try, and not in it. Otherwise, each question would leave a try open.
loop(State, Handle) ->
    receive
        {Who, Ref, Question} ->
            try {_, _} = Handle(Question, State) of
                {Answer, NewState} ->
                    Who ! {Ref, {ok, Answer}},
                    loop(NewState, Handle)
            catch
                Class:Reason:Stack ->
                    Who ! {Ref, {crashed, Class, Reason, Stack}},
                    loop(State, Handle)
            end
    end.

%% The answer. If Handle crashes, this crashes for the same reason.
ask(Server, Question) ->
    Ref = monitor(process, Server),
    Server ! {self(), Ref, Question},
    receive
        {Ref, {ok, Answer}} -> demonitor(Ref, [flush]), Answer;
        {Ref, {crashed, Class, Reason, Stack}} -> demonitor(Ref, [flush]), erlang:raise(Class, Reason, Stack);
        {'DOWN', Ref, _, _, Why} -> exit(Why)
    end.
