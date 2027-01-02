-module(whose_answer).
-export([ask/2, answer/1]).

%% Sends a question, and doesn't wait for the answer. Replace each ?___.
ask(Service, City) ->
    ?___,
    Service ! {self(), ?___, City},
    ?___.

%% Waits for the answer to this question.
answer(?___) ->
    receive ?___ -> Degrees end.
