-module(a_thousand_games).
-export([hall/0, add/4, play/3]).

%% One loop, with a table of all games. Each move is a single step, so nothing can get mixed up.
hall() -> spawn(fun() -> loop(#{}) end).

loop(Games) ->
    receive
        {Who, {add, Name, Rules, State}} ->
            Who ! {self(), ok},
            loop(Games#{Name => {Rules, State}});
        {Who, {play, Name, Move}} ->
            #{Name := {Rules, State}} = Games,
            {Answer, NewState} = Rules(Move, State),
            Who ! {self(), Answer},
            loop(Games#{Name := {Rules, NewState}})
    end.

ask(Hall, Question) ->
    Hall ! {self(), Question},
    receive {Hall, Answer} -> Answer end.

add(Hall, Name, Rules, State) -> ask(Hall, {add, Name, Rules, State}).
play(Hall, Name, Move) -> ask(Hall, {play, Name, Move}).
