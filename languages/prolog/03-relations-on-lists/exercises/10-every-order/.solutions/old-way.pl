:- module(a03_every_order, [next_step/3, every_order/2, balance/3, loses_money/3]).

next_step([[Step|Steps]|Threads], Step, [Steps|Threads]).
next_step([Thread|Threads], Step, [Thread|Rest]) :- next_step(Threads, Step, Rest).

% The old way: a function that returns the list of all orders. Then look things up in that list.
every_order(Threads, Order) :- all_orders(Threads, Orders), member(Order, Orders).

all_orders(Threads, Orders) :-
    (   exclude(==([]), Threads, []) -> Orders = [[]]
    ;   findall([Step|Order],
                ( next_step(Threads, Step, Rest), all_orders(Rest, Os), member(Order, Os) ),
                Orders) ).

balance(Order, Start, End) :- balance(Order, [], Start, End).

balance([], _, End, End).
balance([read(Who)|Order], Memory, Now, End) :- balance(Order, [Who-Now|Memory], Now, End).
balance([write(Who, Amount)|Order], Memory, _, End) :-
    once(member(Who-Seen, Memory)),
    Now is Seen + Amount,
    balance(Order, Memory, Now, End).

loses_money(Threads, Start, Order) :-
    every_order(Threads, Order),
    findall(A, member(write(_, A), Order), As), sum_list(As, Sum),
    balance(Order, Start, End),
    End < Start + Sum.
