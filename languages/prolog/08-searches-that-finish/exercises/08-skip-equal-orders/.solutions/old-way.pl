:- module(a08_skip_equal_orders, [enough_orders/3]).
:- use_module(exercise(03/10)).

:- use_module(library(solution_sequences)).
:- meta_predicate enough_orders(2, +, -).

% The old way: there are too many, so look at the first 1,000.
enough_orders(_, Threads, Order) :- limit(1000, every_order(Threads, Order)).
