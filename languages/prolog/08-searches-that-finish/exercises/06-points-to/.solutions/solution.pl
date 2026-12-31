:- module(a08_points_to, [points_to/3]).

:- table points_to/3.

% points_to(+Statements, ?P, ?X)
points_to(Ss, P, X) :- member(address(P, X), Ss).
points_to(Ss, P, X) :- member(copy(P, Q), Ss), points_to(Ss, Q, X).
points_to(Ss, P, X) :- member(load(P, Q), Ss), points_to(Ss, Q, R), points_to(Ss, R, X).
points_to(Ss, P, X) :- member(store(Q, R), Ss), points_to(Ss, Q, P), points_to(Ss, R, X).
