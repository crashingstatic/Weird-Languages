-module(once).
-export([start/3, ask/3]).

%% Starts a server with this state and these rules.
start(Send, State, Handle) -> spawn(fun() -> loop(Send, State, Handle) end).

loop(Send, State, Handle) ->
    receive
        {question, From, Ref, Question} ->
            {Answer, NewState} = Handle(Question, State),
            Send(From, {answer, Ref, Answer}),
            loop(Send, NewState, Handle)
    end.

%% Sends it again until there's an answer.
ask(Send, Server, Question) ->
    Ref = make_ref(),
    Send(Server, {question, self(), Ref, Question}),
    receive {answer, Ref, Answer} -> Answer
    after 20 -> ask(Send, Server, Question) end.
