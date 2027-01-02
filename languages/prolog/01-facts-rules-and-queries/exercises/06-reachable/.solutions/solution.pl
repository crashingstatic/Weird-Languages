:- module(a01_reachable, [route/3, one_stop/2, reachable/2, via/3]).

flight(lisbon, madrid).
flight(madrid, paris).
flight(paris, berlin).
flight(berlin, oslo).
flight(oslo, tromso).
flight(madrid, rome).
flight(rome, berlin).

% These two rules are the definition of a route. The search isn't in the code at all.

% route(?From, ?To, ?Route): Route is direct, or stop(City, Rest).
route(X, Y, direct) :- flight(X, Y).
route(X, Y, stop(Stop, Rest)) :- flight(X, Stop), route(Stop, Y, Rest).

% Both of these ask `route` a question. The first one knows what the route looks like, and leaves
% a hole for the city. The second one doesn't care about the route.

% one_stop(?From, ?To): exactly one stop.
one_stop(X, Y) :- route(X, Y, stop(_, direct)).

% reachable(?From, ?To): one flight or more.
reachable(X, Y) :- route(X, Y, _).

% via(?From, ?Stop, ?To): from From to Stop, and from Stop to To.
via(X, Stop, Y) :- reachable(X, Stop), reachable(Stop, Y).
