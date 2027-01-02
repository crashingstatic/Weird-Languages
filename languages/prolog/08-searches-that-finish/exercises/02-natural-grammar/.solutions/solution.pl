:- module(a08_natural_grammar, [expression//1]).
:- use_module(exercise(05/03)).

:- table expression//1, product//1.

% expression(-E): numbers with +, -, * and ^. The side that repeats the rule's own name is the side
% that can hold more of the same. `power` starts with a number, so it needs no table.
expression(A + B) --> expression(A), "+", product(B).
expression(A - B) --> expression(A), "-", product(B).
expression(P) --> product(P).

product(A * B) --> product(A), "*", power(B).
product(P) --> power(P).

power(A ^ B) --> number(A), "^", power(B).
power(N) --> number(N).
