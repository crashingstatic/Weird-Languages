:- module(a08_skip_equal_orders, [enough_orders/3]).
:- use_module(exercise(03/10)).

:- meta_predicate enough_orders(2, +, -), orders(+, 2, +, -).

% enough_orders(:Swap, +Threads, -Order)
enough_orders(Swap, Threads, Order) :- orders(none, Swap, Threads, Order).

% Among equal orders, the smallest one always gets through: if it had two neighbors that can swap,
% with the larger in front, then swapping them would give an even smaller one.

% orders(+Last, :Swap, +Threads, -Order): Last is the step before this Order.
orders(_, _, Threads, []) :- finished(Threads).
orders(Last, Swap, Threads, [Step|Order]) :-
    next_step(Threads, Step, Rest),
    \+ ( Step @< Last, call(Swap, Last, Step) ),
    orders(Step, Swap, Rest, Order).

finished([]).
finished([[]|Threads]) :- finished(Threads).
