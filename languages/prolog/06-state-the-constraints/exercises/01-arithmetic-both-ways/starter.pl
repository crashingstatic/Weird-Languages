:- module(a06_arithmetic_both_ways, [size/2, total/2, celsius/2]).

:- use_module(library(clpfd)).

% size(?List, ?N): List has N items.
size([], 0).
size([_|Xs], N) :- N #> 0, ___, size(Xs, N0).

% total(?Numbers, ?Sum): the numbers add up to Sum.
total([], 0).
total([X|Xs], Sum) :- ___, total(Xs, Sum0).

% celsius(?C, ?F): the same temperature on both scales
celsius(C, F) :- ___.
