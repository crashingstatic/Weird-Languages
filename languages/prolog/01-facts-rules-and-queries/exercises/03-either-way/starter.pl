:- module(a01_either_way, [next_to/2, connected/2]).

border(portugal, spain).
border(spain, france).
border(france, italy).

ferry(france, england).

% TASK: This finds one direction. Add the other one.
next_to(X, Y) :- border(X, Y).
next_to(X, Y) :- ___.

% TASK: Replace the blank. A ferry goes both ways too, but it's listed once.
connected(X, Y) :- next_to(X, Y) ; ___.
