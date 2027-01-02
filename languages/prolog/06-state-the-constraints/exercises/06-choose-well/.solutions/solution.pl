:- module(a06_choose_well, [queens/2]).

:- use_module(library(clpfd)).

% queens(+N, ?Queens)
queens(N, Queens) :-
    length(Queens, N),
    Queens ins 1..N,
    all_safe(Queens),
    labeling([ff], Queens).

all_safe([]).
all_safe([Q|Qs]) :- safe_from(Qs, Q, 1), all_safe(Qs).

% safe_from(?Queens, ?Q, +Distance): the first of Queens is Distance columns away from Q.
safe_from([], _, _).
safe_from([Q1|Qs], Q, Distance) :-
    Q #\= Q1,
    abs(Q - Q1) #\= Distance,
    Next is Distance + 1,
    safe_from(Qs, Q, Next).
