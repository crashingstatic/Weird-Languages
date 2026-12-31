:- module(a08_points_to, [points_to/3]).

% The old way: one pass from top to bottom, with a list of what we know so far
points_to(Statements, P, X) :- pass(Statements, [], Known), member(P-X, Known).

pass([], Known, Known).
pass([Statement|Statements], Known0, Known) :-
    findall(P-X, ( effect(Statement, Known0, P-X), \+ member(P-X, Known0) ), New0), sort(New0, New),
    append(New, Known0, Known1),
    pass(Statements, Known1, Known).

effect(address(P, X), _, P-X).
effect(copy(P, Q), Known, P-X) :- member(Q-X, Known).
effect(load(P, Q), Known, P-X) :- member(Q-R, Known), member(R-X, Known).
effect(store(Q, R), Known, P-X) :- member(Q-P, Known), member(R-X, Known).
