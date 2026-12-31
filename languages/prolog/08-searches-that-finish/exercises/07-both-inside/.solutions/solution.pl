:- module(a08_both_inside, [reachable/2, both_inside/1, bad_order/2]).
:- use_module(exercise(04/08)).
:- use_module(exercise(08/07/programs)).

:- table reachable/2.

% reachable(+Lock, ?State)
reachable(Lock, State) :- start(Lock, State).
reachable(Lock, State) :- reachable(Lock, State0), step(Lock, _, State0, State).

% both_inside(+Lock)
both_inside(Lock) :- once(( reachable(Lock, State), bad(Lock, State) )).

bad(Lock, State) :- inside(Lock, 1, State), inside(Lock, 2, State).

% bad_order(+Lock, -Order): there are endlessly many orders, so first we make sure that one of
% them is bad.
bad_order(Lock, Order) :-
    both_inside(Lock),
    start(Lock, State0),
    shortest(Order, ( leads(Lock, State0, Order, State), bad(Lock, State) )).

leads(_, State, [], State).
leads(Lock, State0, [Who|Order], State) :-
    step(Lock, Who, State0, State1), leads(Lock, State1, Order, State).
