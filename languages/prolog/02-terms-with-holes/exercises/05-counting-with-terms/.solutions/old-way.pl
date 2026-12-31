:- module(a02_counting_with_terms, [added/3, doubled/2, less/2]).

% The old way: a loop. Move one from A to B until A is empty.
added(z, B, B).
added(s(A), B, C) :- added(A, s(B), C).

doubled(A, B) :- added(A, A, B).

less(A, B) :- added(A, s(_), B).
