:- module(a07_wait_until_known, [solve_waiting/3]).
:- use_module(exercise(07/02)).

% The old way: do them in the order in which they come.
solve_waiting(Module, Goals, []) :- in_order(Goals, Module).

in_order([], _).
in_order([Goal|Goals], Module) :- solve(Module, Goal), in_order(Goals, Module).
