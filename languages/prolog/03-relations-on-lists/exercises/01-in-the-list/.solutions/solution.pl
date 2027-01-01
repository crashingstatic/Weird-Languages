:- module(a03_in_the_list, [in_list/2, second/2]).

% There's no rule for the empty list. Haskell needs an equation that says `False` for it. Here, no
% rule means no.

% in_list(?X, ?List): X is one of the items in List.
in_list(X, [X|_]).
in_list(X, [_|Rest]) :- in_list(X, Rest).

% second(?X, ?List)
second(X, [_, X|_]).
