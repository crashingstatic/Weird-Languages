:- module(a07_goals_are_terms, [ask/2, name_of/3, mapped/3]).

:- meta_predicate mapped(2, ?, ?).

% ask(+Name, +Args)
ask(Name, Args) :- Goal =.. ___, call(Goal).

% name_of(+Goal, -Name, -N)
name_of(Goal, Name, N) :- ___, length(Args, N).

% mapped(:Goal, ?Xs, ?Ys)
mapped(_Goal, _Xs, _Ys) :- ___.
