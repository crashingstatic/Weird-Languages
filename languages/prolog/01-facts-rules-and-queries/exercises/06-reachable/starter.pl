:- module(a01_reachable, [route/3, one_stop/2, reachable/2, via/3]).

flight(lisbon, madrid).
flight(madrid, paris).
flight(paris, berlin).
flight(berlin, oslo).
flight(oslo, tromso).
flight(madrid, rome).
flight(rome, berlin).

% route(?From, ?To, ?Route): Route is direct, or stop(City, Rest).
route(_From, _To, _Route) :- ___.

% one_stop(?From, ?To): exactly one stop.
one_stop(_From, _To) :- ___.

% reachable(?From, ?To): one flight or more.
reachable(_From, _To) :- ___.

% via(?From, ?Stop, ?To): from From to Stop, and from Stop to To.
via(_From, _Stop, _To) :- ___.
