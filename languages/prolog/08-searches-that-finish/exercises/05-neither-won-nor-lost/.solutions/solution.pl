:- module(a08_neither_won_nor_lost, [win/2, outcome/3]).

:- table win/2.

% stones: take 1, 2 or 3 from a pile. Whoever can't take any loses.
move(stones, N, M) :- between(1, 3, Taken), M is N - Taken, M >= 0.
% garden: walk along the paths. You can go back and forth between a and b.
move(garden, a, b).
move(garden, b, a).
move(garden, b, c).
move(garden, c, d).
move(garden, e, a).
move(garden, e, d).
move(garden, f, e).

:- meta_predicate truth(0, -).

% truth(:Goal, -Truth): Truth is yes, no or undefined.
truth(Goal, Truth) :-
    (   call_delays(Goal, Condition) ->
        ( Condition == true -> Truth = yes ; Truth = undefined )
    ;   Truth = no ).

% win(+Game, +Position)
win(Game, X) :- move(Game, X, Y), tnot(win(Game, Y)).

% outcome(+Game, +Position, -Outcome)
outcome(Game, X, Outcome) :- truth(win(Game, X), Truth), means(Truth, Outcome).

means(yes, won).
means(no, lost).
means(undefined, draw).
