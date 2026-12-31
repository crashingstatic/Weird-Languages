:- module(a01_either_way, [next_to/2, connected/2]).

border(portugal, spain).
border(spain, france).
border(france, italy).

ferry(france, england).

% Two rules, and both count. Neither one is the "default".
next_to(X, Y) :- border(X, Y).
next_to(X, Y) :- border(Y, X).

connected(X, Y) :- next_to(X, Y) ; ferry(X, Y) ; ferry(Y, X).
