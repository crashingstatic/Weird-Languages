:- module(a04_cut_the_rest, [grade/2, merged/3]).

% All cuts here are green. Each rule states its whole condition, and the cut only says that no
% other rule can be right as well.

% grade(+Score, ?Grade): high from 90, mid from 50, low below that
grade(Score, high) :- Score >= 90, !.
grade(Score, mid) :- Score >= 50, Score < 90, !.
grade(Score, low) :- Score < 50.

% merged(+Xs, +Ys, ?Zs): Xs and Ys are sorted, and Zs has the items of both, in order.
merged([], Ys, Ys) :- !.
merged(Xs, [], Xs) :- !.
merged([X|Xs], [Y|Ys], [X|Zs]) :- X =< Y, !, merged(Xs, [Y|Ys], Zs).
merged([X|Xs], [Y|Ys], [Y|Zs]) :- X >= Y, merged([X|Xs], Ys, Zs).
