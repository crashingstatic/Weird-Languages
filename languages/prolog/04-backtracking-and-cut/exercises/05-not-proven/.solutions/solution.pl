:- module(a04_not_proven, [stray/1, strangers/2, absent/2]).

pet(rex).    pet(tom).    pet(kit).
owns(ann, rex).

person(ann).    person(bob).    person(cat).
friends(ann, bob).

% Pet is known by the time that \+ looks at it.
stray(Pet) :- pet(Pet), \+ owns(_, Pet).

% With B unknown, the starter asked whether A has no friends at all.
strangers(A, B) :-
    person(A), person(B), dif(A, B),
    \+ friends(A, B), \+ friends(B, A).

% There's no order that helps here, because X may never be known. So this has no \+ at all. It
% says how X relates to each item.
absent(_, []).
absent(X, [Y|Ys]) :- dif(X, Y), absent(X, Ys).
