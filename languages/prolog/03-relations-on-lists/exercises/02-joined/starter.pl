:- module(a03_joined, [joined/3]).

% joined(?Xs, ?Ys, ?Zs): Zs is Xs followed by Ys.
joined([], Ys, ___).
joined([X|Xs], Ys, ___) :- ___.
