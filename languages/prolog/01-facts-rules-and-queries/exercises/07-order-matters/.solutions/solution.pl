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

% Each rule asks a fact first. That fills in P, so the question about ancestors that follows is a
% smaller one.

% ancestor(?Ancestor, ?Descendant)
ancestor(A, D) :- parent(A, D).
ancestor(A, D) :- parent(P, D), ancestor(A, P).

% inside(?Thing, ?Box)
inside(Thing, Box) :- in(Thing, Box).
inside(Thing, Box) :- in(Thing, Other), inside(Other, Box).
