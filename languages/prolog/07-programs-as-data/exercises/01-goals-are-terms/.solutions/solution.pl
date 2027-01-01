:- module(a07_goals_are_terms, [ask/2, name_of/3, mapped/3]).

:- meta_predicate mapped(2, ?, ?).

% ask(+Name, +Args)
ask(Name, Args) :- Goal =.. [Name|Args], call(Goal).

% name_of(+Goal, -Name, -N)
name_of(Goal, Name, N) :- Goal =.. [Name|Args], length(Args, N).

% mapped(:Goal, ?Xs, ?Ys). The library calls it maplist/3. You've used maplist/2 for the Sudoku.
% Parts are always added at the end. So <(3) asks 3 < X, and Haskell's (< 3) asks x < 3.
mapped(_, [], []).
mapped(Goal, [X|Xs], [Y|Ys]) :- call(Goal, X, Y), mapped(Goal, Xs, Ys).
