:- module(a01_order_matters, [ancestor/2, inside/2]).

parent(eve, dan).
parent(dan, cat).
parent(cat, ann).
parent(cat, bob).
parent(ann, zoe).

in(coin, purse).
in(purse, bag).
in(key, bag).
in(bag, car).

% The old way: put the simple case first, and leave the conditions alone, because `a && b`
% and `b && a` mean the same.
ancestor(A, D) :- parent(A, D).
ancestor(A, D) :- ancestor(A, P), parent(P, D).

inside(Thing, Box) :- in(Thing, Box).
inside(Thing, Box) :- inside(Other, Box), in(Thing, Other).
