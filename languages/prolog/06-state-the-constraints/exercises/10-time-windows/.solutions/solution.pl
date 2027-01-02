:- module(a06_time_windows, [earliest/3]).

:- use_module(library(clpfd)).

% earliest(+Events, +Rules, -Times)
earliest(Events, Rules, Times) :-
    in_order(Events, 0, Times, Minutes),
    all_hold(Rules, Times),
    once(label(Minutes)).

% in_order(+Events, ?Now, -Times, -Minutes): none of the Events is before Now, and none is before
% the one in front of it.
in_order([], _, [], []).
in_order([Event|Events], Now, [Event-T|Times], [T|Minutes]) :-
    T in 0..1440, T #>= Now, in_order(Events, T, Times, Minutes).

all_hold([], _).
all_hold([Rule|Rules], Times) :- holds(Rule, Times), all_hold(Rules, Times).

holds(from(E, Min), Times) :- member(E-T, Times), T #>= Min.
holds(until(E, Max), Times) :- member(E-T, Times), T #=< Max.
holds(at_most(E1, E2, Max), Times) :- member(E1-T1, Times), member(E2-T2, Times), T2 - T1 #=< Max.
holds(at_least(E1, E2, Min), Times) :- member(E1-T1, Times), member(E2-T2, Times), T2 - T1 #>= Min.
