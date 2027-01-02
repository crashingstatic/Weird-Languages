:- module(a04_not_proven, [stray/1, strangers/2, absent/2]).

% The old way: find the candidates first, and then test each one with an `if not`.
pet(rex).    pet(tom).    pet(kit).
owns(ann, rex).

person(ann).    person(bob).    person(cat).
friends(ann, bob).

stray(Pet) :- pet(Pet), \+ owns(_, Pet).

strangers(A, B) :-
    person(A), person(B), dif(A, B),
    \+ friends(A, B), \+ friends(B, A).

absent(X, List) :- \+ member(X, List).
