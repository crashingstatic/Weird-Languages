:- module(a01_reachable, [one_stop/2, reachable/2, via/3]).

flight(lisbon, madrid).
flight(madrid, paris).
flight(paris, berlin).
flight(berlin, oslo).
flight(oslo, tromso).
flight(madrid, rome).

one_stop(X, Y) :- flight(X, Stop), flight(Stop, Y).

% The old way: a loop with a limit that looked large enough at the time.
reachable(X, Y) :- flight(X, Y).
reachable(X, Y) :- one_stop(X, Y).
reachable(X, Y) :- flight(X, Stop), one_stop(Stop, Y).

via(X, Stop, Y) :- reachable(X, Stop), reachable(Stop, Y).
