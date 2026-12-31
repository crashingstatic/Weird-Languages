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

% These are all true. TASK: Change their order until every question ends.

% ancestor(?Ancestor, ?Descendant)
ancestor(A, D) :- ancestor(A, P), parent(P, D).
ancestor(A, D) :- parent(A, D).

% inside(?Thing, ?Box)
inside(Thing, Box) :- inside(Other, Box), in(Thing, Other).
inside(Thing, Box) :- in(Thing, Box).
