-module(once).
-export([start/3, ask/3]).

%% Starts a server with this state and these rules. It remembers what it has answered to whom.
start(Send, State, Handle) -> spawn(fun() -> loop(Send, State, Handle, #{}) end).

loop(Send, State, Handle, Answers) ->
    receive
        {question, From, Id, _} when is_map_key(Id, Answers) ->
            Send(From, {answer, Id, maps:get(Id, Answers)}),
            loop(Send, State, Handle, Answers);
        {question, From, Id, Question} ->
            {Answer, NewState} = Handle(Question, State),
            Send(From, {answer, Id, Answer}),
            loop(Send, NewState, Handle, Answers#{Id => Answer})
    end.

%% Asks again until there's an answer. It's the same question each time, so it keeps its number.
ask(Send, Server, Question) -> ask(Send, Server, Question, make_ref()).

ask(Send, Server, Question, Id) ->
    Send(Server, {question, self(), Id, Question}),
    receive {answer, Id, Answer} -> Answer
    after 20 -> ask(Send, Server, Question, Id) end.
