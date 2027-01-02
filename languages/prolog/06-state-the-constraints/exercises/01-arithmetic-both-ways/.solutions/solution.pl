:- module(a06_arithmetic_both_ways, [size/2, total/2, celsius/2]).

:- use_module(library(clpfd)).

% These are the textbook rules, with #= in place of `is`. The conditions could stand in any order
% and still be true. This order also makes the search end: N gets smaller before we look for the
% rest.

% size(?List, ?N): List has N items.
size([], 0).
size([_|Xs], N) :- N #> 0, N #= N0 + 1, size(Xs, N0).

% total(?Numbers, ?Sum): the numbers add up to Sum.
total([], 0).
total([X|Xs], Sum) :- Sum #= X + Sum0, total(Xs, Sum0).

% celsius(?C, ?F): the same temperature on both scales
celsius(C, F) :- 5 * F #= 9 * C + 160.
