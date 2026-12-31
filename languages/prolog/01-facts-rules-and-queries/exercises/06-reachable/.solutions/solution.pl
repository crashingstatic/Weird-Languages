:- module(a01_reachable, [one_stop/2, reachable/2, via/3]).

flight(lisbon, madrid).
flight(madrid, paris).
flight(paris, berlin).
flight(berlin, oslo).
flight(oslo, tromso).
flight(madrid, rome).

% one_stop(?From, ?To): two flights.
one_stop(X, Y) :- flight(X, Stop), flight(Stop, Y).

% These two rules are the definition of a route. The search isn't in the code at all.

% reachable(?From, ?To): one flight or more.
reachable(X, Y) :- flight(X, Y).
reachable(X, Y) :- flight(X, Stop), reachable(Stop, Y).

% via(?From, ?Stop, ?To): from From to Stop, and from Stop to To.
via(X, Stop, Y) :- reachable(X, Stop), reachable(Stop, Y).
