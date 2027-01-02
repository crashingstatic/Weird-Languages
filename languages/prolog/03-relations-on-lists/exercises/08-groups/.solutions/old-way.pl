:- module(a03_groups, [groups/2]).

% The old way: a loop that remembers the current group.
groups([], []).
groups([X|Xs], Groups) :- walk(Xs, X, [X], Groups).

walk([], _, Group, [Group]).
walk([Y|Ys], X, Group, Groups) :-
    (   Y == X -> walk(Ys, X, [Y|Group], Groups)
    ;   Groups = [Group|More], walk(Ys, Y, [Y], More) ).
