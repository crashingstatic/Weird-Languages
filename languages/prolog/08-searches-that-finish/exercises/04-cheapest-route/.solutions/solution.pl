:- module(a08_cheapest_route, [cheapest/3, route/3]).

:- table cheapest(_, _, min).

% fare(From, To, Price)
fare(oslo, berlin, 40).
fare(oslo, paris, 90).
fare(berlin, paris, 30).
fare(berlin, rome, 60).
fare(berlin, lisbon, 80).
fare(lisbon, rome, -30).
fare(paris, oslo, 80).
fare(paris, rome, 50).
fare(rome, athens, 60).
fare(athens, berlin, 45).

% cheapest(?From, ?To, -Cost)
cheapest(A, B, Cost) :- fare(A, B, Cost).
cheapest(A, C, Cost) :- cheapest(A, B, Cost0), fare(B, C, Price), Cost is Cost0 + Price.

% route(+From, +To, -Stops): a flight is the right one if its price, and the lowest price for the
% rest, add up to the lowest price for everything.
route(A, B, [A, B]) :- cheapest(A, B, Cost), fare(A, B, Cost).
route(A, C, [A|Stops]) :-
    cheapest(A, C, Cost),
    fare(A, B, Price), cheapest(B, C, Rest), Cost =:= Price + Rest,
    route(B, C, Stops).
