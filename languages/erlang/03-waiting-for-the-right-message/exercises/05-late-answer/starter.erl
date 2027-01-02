-module(late_answer).
-export([start/1, ask/3]).

%% Starts a server, which answers each question with Work(Question), one after the other.
start(_Work) -> ?___.

%% {ok, Answer}, or too_late if there's none within Ms milliseconds.
ask(_Server, _Question, _Ms) -> ?___.
