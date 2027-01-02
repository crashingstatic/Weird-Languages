:- module(a04_cut_the_rest, [grade/2, merged/3]).

% The old way: else-if. Each rule relies on the ones above it.
grade(Score, high) :- Score >= 90, !.
grade(Score, mid) :- Score >= 50, !.
grade(_, low).

merged([], Ys, Ys) :- !.
merged(Xs, [], Xs) :- !.
merged([X|Xs], [Y|Ys], [X|Zs]) :- X =< Y, !, merged(Xs, [Y|Ys], Zs).
merged(Xs, [Y|Ys], [Y|Zs]) :- merged(Xs, Ys, Zs).
