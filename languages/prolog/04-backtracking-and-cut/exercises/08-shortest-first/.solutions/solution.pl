:- module(a04_shortest_first, [shortest/2, shortest/3, move/3, measure/2]).

:- meta_predicate shortest(?, 0), shortest(+, ?, 0).

% Goal only sees a list of a known length. So a search that would run forever has to stop when the
% list is full.

% shortest(?List, :Goal): Goal is true, with the shortest List first
shortest(List, Goal) :- length(List, _), call(Goal).

% shortest(+Max, ?List, :Goal): the same, for lists of at most Max items
shortest(Max, List, Goal) :- between(0, Max, N), length(List, N), call(Goal).

% The jugs hold 3 and 5 gallons. A state is jugs(Small, Big).

% move(+Jugs0, ?Move, ?Jugs)
move(jugs(_, B), fill(small), jugs(3, B)).
move(jugs(S, _), fill(big), jugs(S, 5)).
move(jugs(_, B), empty(small), jugs(0, B)).
move(jugs(S, _), empty(big), jugs(S, 0)).
move(jugs(S0, B0), pour(small, big), jugs(S, B)) :-
    Amount is min(S0, 5 - B0), S is S0 - Amount, B is B0 + Amount.
move(jugs(S0, B0), pour(big, small), jugs(S, B)) :-
    Amount is min(B0, 3 - S0), S is S0 + Amount, B is B0 - Amount.

% moves(+Jugs0, ?Moves, ?Jugs): this list of moves leads from Jugs0 to Jugs.
moves(Jugs, [], Jugs).
moves(Jugs0, [Move|Moves], Jugs) :- move(Jugs0, Move, Jugs1), moves(Jugs1, Moves, Jugs).

% measure(+Gallons, -Moves)
measure(Gallons, Moves) :-
    once(shortest(Moves, ( moves(jugs(0, 0), Moves, Jugs), one_has(Gallons, Jugs) ))).

one_has(Gallons, jugs(Gallons, _)).
one_has(Gallons, jugs(_, Gallons)).
