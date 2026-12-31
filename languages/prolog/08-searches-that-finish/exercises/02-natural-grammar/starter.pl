:- module(a08_natural_grammar, [expression//1]).
:- use_module(exercise(05/03)).

:- table expression//1, product//1.

% expression(-E): numbers with +, - and *
expression(A + B) --> ___.
expression(A - B) --> ___.
expression(P) --> product(P).

product(A * B) --> ___.
product(N) --> number(N).
