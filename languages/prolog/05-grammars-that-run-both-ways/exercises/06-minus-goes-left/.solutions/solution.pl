:- module(a05_minus_goes_left, [expression//1]).
:- use_module(exercise(05/03)).

% Each `rest` rule gets the expression so far, and makes it the left side of a bigger one.

% expression(-E): numbers with +, - and *
expression(E) --> product(P), rest_of_sum(P, E).

rest_of_sum(E, E) --> [].
rest_of_sum(E0, E) --> "+", product(P), rest_of_sum(E0 + P, E).
rest_of_sum(E0, E) --> "-", product(P), rest_of_sum(E0 - P, E).

product(P) --> number(N), rest_of_product(N, P).

rest_of_product(P, P) --> [].
rest_of_product(P0, P) --> "*", number(N), rest_of_product(P0 * N, P).
