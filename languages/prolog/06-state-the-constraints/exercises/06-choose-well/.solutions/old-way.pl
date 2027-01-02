:- module(a06_choose_well, [queens/2]).

:- use_module(library(clpfd)).

% The old way: place one queen after the other, and check each against those before her.
queens(N, Queens) :- numlist(1, N, Rows), place(Rows, [], Placed), reverse(Placed, Queens).

place([], Placed, Placed).
place(Rows, Placed, Queens) :-
    select(Row, Rows, Rest), safe(Placed, Row, 1), place(Rest, [Row|Placed], Queens).

safe([], _, _).
safe([Q|Qs], Row, Distance) :- abs(Row - Q) =\= Distance, Next is Distance + 1, safe(Qs, Row, Next).
