:- module(a08_natural_grammar, [expression//1]).
:- use_module(exercise(05/03)).

:- table expression//1.

% expression(-E): numbers with +, -, * and ^
expression(_E) --> { ___ }.
