-module(once).
-export([start/3, ask/3]).

%% Starts a server with this state and these rules. It sends its answers with Send(To, Message).
start(Send, State, Handle) -> ?___.

%% Asks the server a question with Send(To, Message), and returns the answer. Never gives up.
ask(Send, Server, Question) -> ?___.
