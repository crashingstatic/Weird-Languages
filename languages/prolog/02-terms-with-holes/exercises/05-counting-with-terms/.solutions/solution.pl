:- module(a02_counting_with_terms, [added/3, doubled/2, less/2]).

% Numbers are z, s(z), s(s(z)), ...

% Each step takes one s off A and off C. So a known C limits the search, even if A isn't known.

% added(?A, ?B, ?C): A + B = C
added(z, B, B).
added(s(A), B, s(C)) :- added(A, B, C).

% doubled(?A, ?B): B is twice A
doubled(A, B) :- added(A, A, B).

% less(?A, ?B): A < B. s(_) is any number that isn't zero.
less(A, B) :- added(A, s(_), B).
