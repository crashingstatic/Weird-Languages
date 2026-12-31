:- module(a07_goals_are_terms, [ask/2, name_of/3, kept/3]).

:- meta_predicate kept(1, ?, ?).

% ask(+Name, +Args)
ask(Name, Args) :- Goal =.. ___, call(Goal).

% name_of(+Goal, -Name, -N)
name_of(Goal, Name, N) :- ___, length(Args, N).

% kept(:Test, +List, -Kept)
kept(_, [], []).
kept(Test, [X|Xs], [X|Kept]) :- ___, kept(Test, Xs, Kept).
kept(Test, [X|Xs], Kept) :- ___, kept(Test, Xs, Kept).
