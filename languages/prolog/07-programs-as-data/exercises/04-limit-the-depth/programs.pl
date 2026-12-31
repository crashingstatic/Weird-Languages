:- module(programs, []).
% The programs that your interpreter runs. Don't change them.

parent(eve, dan).
parent(dan, cat).
parent(cat, ann).
parent(cat, bob).
parent(ann, zoe).

% True, and in the wrong order.
ancestor(A, D) :- ancestor(A, P), parent(P, D).
ancestor(A, D) :- parent(A, D).

train(paris, lyon).
train(lyon, milan).
train(milan, paris).
train(milan, rome).

reachable(X, Y) :- reachable(X, Z), train(Z, Y).
reachable(X, Y) :- train(X, Y).

% Five short branches
family([A, B, C, D, E]) :- parent(A, B), parent(B, C), parent(C, D), parent(D, E).
