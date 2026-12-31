:- module(a05_minus_goes_left, [expression//1]).
:- use_module(exercise(05/03)).

% The old way: one rule for each operator, turned around so that it ends.
expression(P) --> product(P).
expression(P + E) --> product(P), "+", expression(E).
expression(P - E) --> product(P), "-", expression(E).

product(N) --> number(N).
product(N * P) --> number(N), "*", product(P).
