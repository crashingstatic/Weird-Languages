-module(late_answer).
-export([start/1, ask/3]).

start(Work) -> spawn(fun() -> loop(Work) end).

loop(Work) ->
    receive {question, Asker, Question} -> Asker ! {answer, Work(Question)} end,
    loop(Work).

%% A messenger asks, and brings back exactly one result.
ask(Server, Question, Ms) ->
    Me = self(),
    Ref = make_ref(),
    spawn(fun() -> Me ! {Ref, wait_for(Server, Question, Ms)} end),
    receive {Ref, Result} -> Result end.

%% This runs in the messenger. When it has given up, it's gone, and so is its mailbox.
wait_for(Server, Question, Ms) ->
    Server ! {question, self(), Question},
    receive {answer, Answer} -> {ok, Answer}
    after Ms -> too_late
    end.
