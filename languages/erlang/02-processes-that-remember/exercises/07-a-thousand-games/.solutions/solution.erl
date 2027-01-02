-module(a_thousand_games).
-export([hall/0, add/4, play/3]).

%% A place for games: a process. It only knows who to ask.
hall() -> spawn(fun() -> hall(#{}) end).

add(Hall, Name, Rules, State) ->
    Hall ! {add, self(), Name, spawn(fun() -> game(Rules, State) end)},
    receive added -> ok end.

play(Hall, Name, Move) ->
    Hall ! {play, self(), Name, Move},
    receive {answer, Answer} -> Answer end.

hall(Games) ->
    receive
        {add, Who, Name, Game} ->
            Who ! added,
            hall(Games#{Name => Game});
        {play, Who, Name, Move} ->
            map_get(Name, Games) ! {move, Who, Move},
            hall(Games)
    end.

%% Each game is a process with its own state. Its moves wait in its own mailbox, and nobody else's do.
game(Rules, State) ->
    receive
        {move, Who, Move} ->
            {Answer, NewState} = Rules(Move, State),
            Who ! {answer, Answer},
            game(Rules, NewState)
    end.
