:- module(a08_neither_won_nor_lost, [win/2, outcome/3]).

move(stones, N, M) :- between(1, 3, Taken), M is N - Taken, M >= 0.
move(garden, a, b).
move(garden, b, a).
move(garden, b, c).
move(garden, c, d).
move(garden, e, a).
move(garden, e, d).
move(garden, f, e).

% The old way: minimax with true and false, and a list of the positions that we've been to
win(Game, X) :- wins(Game, X, [X]), !.

wins(Game, X, Seen) :- move(Game, X, Y), \+ member(Y, Seen), \+ wins(Game, Y, [Y|Seen]).

outcome(Game, X, Outcome) :- ( win(Game, X) -> Outcome = won ; Outcome = lost ).
