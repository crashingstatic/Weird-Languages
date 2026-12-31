:- module(a06_run_length, [encoded/2]).

:- use_module(library(clpfd)).

% The old way: walk along the list, and count.
encoded([], []).
encoded([X|Xs], Runs) :- count(Xs, X, 1, Runs).

count([], X, N, [X*N]).
count([Y|Ys], X, N, Runs) :-
    (   Y == X -> N1 is N + 1, count(Ys, X, N1, Runs)
    ;   Runs = [X*N|Runs1], count(Ys, Y, 1, Runs1) ).
