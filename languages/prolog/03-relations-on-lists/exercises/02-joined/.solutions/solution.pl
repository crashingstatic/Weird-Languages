:- module(a03_joined, [joined/3]).

% joined(?Xs, ?Ys, ?Zs): Zs is Xs followed by Ys.

% There's no "return" here. The second rule takes the same item off two lists, and it doesn't care
% which of the two was known.
%
% Leave out the items, and this is `added` from 02/05.
joined([], Ys, Ys).
joined([X|Xs], Ys, [X|Zs]) :- joined(Xs, Ys, Zs).
