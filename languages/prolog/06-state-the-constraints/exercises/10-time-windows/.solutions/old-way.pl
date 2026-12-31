:- module(a06_time_windows, [earliest/3]).

:- use_module(library(clpfd)).

% The old way: go through the events, and do each one as soon as you can.
earliest(Events, Rules, Times) :-
    go(Events, 0, Rules, [], Times), \+ ( member(Rule, Rules), \+ holds(Rule, Times) ).

go([], _, _, Done, Times) :- reverse(Done, Times).
go([Event|Events], Now, Rules, Done, Times) :-
    findall(T, ( member(from(Event, T), Rules)
               ; member(at_least(E, Event, Min), Rules), member(E-T0, Done), T is T0 + Min ), Ts),
    max_list([Now|Ts], T),
    go(Events, T, Rules, [Event-T|Done], Times).

holds(from(E, Min), Times) :- member(E-T, Times), T >= Min.
holds(until(E, Max), Times) :- member(E-T, Times), T =< Max.
holds(at_most(E1, E2, Max), Times) :- member(E1-T1, Times), member(E2-T2, Times), T2 - T1 =< Max.
holds(at_least(E1, E2, Min), Times) :- member(E1-T1, Times), member(E2-T2, Times), T2 - T1 >= Min.
