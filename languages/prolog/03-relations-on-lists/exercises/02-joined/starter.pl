:- module(a03_joined, [joined/3]).

% joined(?Xs, ?Ys, ?Zs): Zs is Xs followed by Ys.

% TASK: joining the empty list and Ys gives ...
joined([], Ys, ___).

% TASK: the result starts with X too. What is true of the rests?
joined([X|Xs], Ys, [X|Zs]) :- ___.
