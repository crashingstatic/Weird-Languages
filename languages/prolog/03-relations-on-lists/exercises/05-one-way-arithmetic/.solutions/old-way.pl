:- module(a03_one_way_arithmetic, [size/2, total/2, longer/2]).

% The old way: the textbook recursion. It returns the right number for every list.
size([], 0).
size([_|Xs], N) :- size(Xs, N0), N is N0 + 1.

total([], 0).
total([X|Xs], Sum) :- total(Xs, Sum0), Sum is Sum0 + X.

longer(List1, List2) :- size(List1, N1), size(List2, N2), N1 > N2.
