:- module(a01_reachable, [one_stop/2, reachable/2, via/3]).

flight(lisbon, madrid).
flight(madrid, paris).
flight(paris, berlin).
flight(berlin, oslo).
flight(oslo, tromso).
flight(madrid, rome).

% one_stop(?From, ?To): two flights.
one_stop(_From, _To) :- ___.

% reachable(?From, ?To): one flight or more.
reachable(_From, _To) :- ___.

% via(?From, ?Stop, ?To): from From to Stop, and from Stop to To.
via(_From, _Stop, _To) :- ___.
