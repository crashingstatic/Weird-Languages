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
cheapest(_From, _To, _Cost) :- ___.

% route(+From, +To, -Stops)
route(_From, _To, _Stops) :- ___.
