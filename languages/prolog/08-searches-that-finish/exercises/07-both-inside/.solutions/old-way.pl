:- module(a08_both_inside, [reachable/2, both_inside/1, bad_order/2]).
:- use_module(exercise(04/08)).
:- use_module(exercise(08/07/programs)).

% The old way: try the orders that come to mind, with up to 12 steps.
reachable(Lock, State) :-
    usual_order(Order), start(Lock, State0), along(Lock, State0, Order, _, State).

both_inside(Lock) :- once(bad_order(Lock, _)).

bad_order(Lock, Order) :-
    usual_order(Whole), start(Lock, State0),
    once(( along(Lock, State0, Whole, Order, State), bad(Lock, State) )).

bad(Lock, State) :- inside(Lock, 1, State), inside(Lock, 2, State).

usual_order([1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2]).      % one after the other
usual_order([1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2]).      % in turns

% along(+Lock, +State0, +Whole, -Part, -State): the first Part of the Whole order leads to State.
along(_, State, _, [], State).
along(Lock, State0, [Who|Whole], Part, State) :-
    (   step(Lock, Who, State0, State1) ->
        Part = [Who|Part1], along(Lock, State1, Whole, Part1, State)
    ;   along(Lock, State0, Whole, Part, State) ).       % this one has to wait
