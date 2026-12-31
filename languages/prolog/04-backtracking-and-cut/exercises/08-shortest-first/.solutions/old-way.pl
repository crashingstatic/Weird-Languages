:- module(a04_shortest_first, [shortest/2, shortest/3, move/3, measure/2]).

:- meta_predicate shortest(?, 0), shortest(+, ?, 0).

% The old way: find all answers, and take the shortest one.
shortest(List, Goal) :-
    findall(N-List, ( call(Goal), length(List, N) ), Found), keysort(Found, Sorted),
    member(_-List, Sorted).

shortest(Max, List, Goal) :- shortest(List, Goal), length(List, N), N =< Max.

move(jugs(_, B), fill(small), jugs(3, B)).
move(jugs(S, _), fill(big), jugs(S, 5)).
move(jugs(_, B), empty(small), jugs(0, B)).
move(jugs(S, _), empty(big), jugs(S, 0)).
move(jugs(S0, B0), pour(small, big), jugs(S, B)) :-
    Amount is min(S0, 5 - B0), S is S0 - Amount, B is B0 + Amount.
move(jugs(S0, B0), pour(big, small), jugs(S, B)) :-
    Amount is min(B0, 3 - S0), S is S0 + Amount, B is B0 - Amount.

% The old way: depth-first search, with a list of the states it has seen.
measure(Gallons, Moves) :- once(search(jugs(0, 0), Gallons, [jugs(0, 0)], Moves)).

search(jugs(S, B), Gallons, _, []) :- ( S =:= Gallons ; B =:= Gallons ), !.
search(Jugs0, Gallons, Seen, [Move|Moves]) :-
    move(Jugs0, Move, Jugs), \+ member(Jugs, Seen), search(Jugs, Gallons, [Jugs|Seen], Moves).
