:- module(a04_not_proven, [stray/1, strangers/2, absent/2]).

pet(rex).    pet(tom).    pet(kit).
owns(ann, rex).

person(ann).    person(bob).    person(cat).
friends(ann, bob).

% These are right for "is it true?", and wrong for "which?".

stray(Pet) :- \+ owns(_, Pet), pet(Pet).

strangers(A, B) :-
    person(A),
    \+ friends(A, B), \+ friends(B, A),
    person(B), dif(A, B).

absent(X, List) :- \+ member(X, List).
