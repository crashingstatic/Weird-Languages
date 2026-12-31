:- module(a08_natural_grammar, [expression//1]).
:- use_module(exercise(05/03)).

:- table expression//1, product//1.

% expression(-E): numbers with +, - and *
expression(A + B) --> expression(A), "+", product(B).
expression(A - B) --> expression(A), "-", product(B).
expression(P) --> product(P).

product(A * B) --> product(A), "*", number(B).
product(N) --> number(N).
