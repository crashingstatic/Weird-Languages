:- module(a06_run_length, [encoded/2]).

:- use_module(library(clpfd)).

% encoded(?List, ?Runs): Runs has X*N for N times X.
encoded([], []).
encoded([X|Xs], [X*N|Runs]) :-
    N #>= 1, N #= More + 1,
    run(X, More, Xs, Rest),
    encoded(Rest, Runs).

% run(?X, ?N, ?List, ?Rest): List starts with N times X, and Rest is what comes after them. It
% doesn't start with X.
run(_, 0, [], []).
run(X, 0, [Y|Ys], [Y|Ys]) :- dif(X, Y).
run(X, N, [X|Xs], Rest) :- N #>= 1, N #= More + 1, run(X, More, Xs, Rest).
