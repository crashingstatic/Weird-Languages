-module(a_thousand_games).
-export([hall/0, add/4, play/3]).

%% A place for games: a process. It's empty at first.
hall() -> ?___.

%% Adds a game, and returns ok. Rules(Move, State) is {Answer, NewState}.
add(_Hall, _Name, _Rules, _State) -> ?___.

%% Makes a move, and returns the answer.
play(_Hall, _Name, _Move) -> ?___.
