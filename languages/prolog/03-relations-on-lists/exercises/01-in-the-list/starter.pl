:- module(a03_in_the_list, [in_list/2, second/2]).

% in_list(?X, ?List): X is one of the items in List.
% TASK: The first rule only finds X at the front. What can you say about the rest?
in_list(X, [X|_]).
in_list(X, [_|Rest]) :- ___.

% second(?X, ?List): X is the second item.
second(X, ___).
