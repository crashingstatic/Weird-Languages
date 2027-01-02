:- module(a03_one_way_arithmetic, [size/2, total/2, longer/2]).

% `is` gives these a direction. Since they can only go forward, they say so.

% size(+List, ?N): List has N items.
size(List, N) :- must_be(list, List), size(List, 0, N).

% The second argument is the count so far. Nothing is left to do after the recursive call, so
% Prolog doesn't need to remember where it came from.
size([], N, N).
size([_|Xs], N0, N) :- N1 is N0 + 1, size(Xs, N1, N).

% total(+Numbers, ?Sum): the numbers add up to Sum.
total(Numbers, Sum) :- must_be(list, Numbers), total(Numbers, 0, Sum).

total([], Sum, Sum).
total([X|Xs], Sum0, Sum) :- Sum1 is Sum0 + X, total(Xs, Sum1, Sum).

% longer(?List1, ?List2): List1 has more items.
% No number, so no direction. Take one item off each, until the second list has none left.
longer([_|_], []).
longer([_|Xs], [_|Ys]) :- longer(Xs, Ys).
