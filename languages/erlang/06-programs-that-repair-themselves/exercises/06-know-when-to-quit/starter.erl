-module(know_when_to_quit).
-export([keep/2]).

%% Runs Fun in a process of its own, and again at once when it has ended. If there's no point anymore, it
%% exits with {gave_up, Why}.
keep(_Clock, _Fun) -> ?___.
