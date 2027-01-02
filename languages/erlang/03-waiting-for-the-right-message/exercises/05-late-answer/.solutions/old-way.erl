-module(late_answer).
-export([start/1, ask/3]).

start(Work) -> spawn(fun() -> loop(Work) end).

loop(Work) ->
    receive {question, Asker, Id, Question} -> Asker ! {answer, Id, Work(Question)} end,
    loop(Work).

%% Each question has an id. So an answer that's late belongs to an id that nobody waits for any more, and
%% it's ignored.
ask(Server, Question, Ms) ->
    Id = make_ref(),
    Server ! {question, self(), Id, Question},
    receive {answer, Id, Answer} -> {ok, Answer}
    after Ms -> too_late
    end.
