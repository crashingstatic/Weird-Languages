:- module(a01_reachable, [route/3, one_stop/2, reachable/2, via/3]).

flight(lisbon, madrid).
flight(madrid, paris).
flight(paris, berlin).
flight(berlin, oslo).
flight(oslo, tromso).
flight(madrid, rome).
flight(rome, berlin).

% The old way: a loop with a limit that looked large enough at the time.
route(X, Y, direct) :- flight(X, Y).
route(X, Y, stop(A, direct)) :- flight(X, A), flight(A, Y).
route(X, Y, stop(A, stop(B, direct))) :- flight(X, A), flight(A, B), flight(B, Y).

one_stop(X, Y) :- flight(X, Stop), flight(Stop, Y).

reachable(X, Y) :- route(X, Y, _).

via(X, Stop, Y) :- reachable(X, Stop), reachable(Stop, Y).
