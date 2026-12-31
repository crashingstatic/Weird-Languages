:- module(a03_in_the_list, [in_list/2, second/2]).

% in_list(?X, ?List): X is one of the items in List.
% The first rule is done: X is in a list if it's the first item.
in_list(X, [X|_]).
% TASK: or it's somewhere in the rest.
in_list(X, [_|Rest]) :- ___.

% second(?X, ?List)
% TASK: replace the blank with a list whose second item is X.
second(X, ___).
