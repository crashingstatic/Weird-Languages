:- module(programs, []).
% The programs that your interpreter runs.

parent(eve, dan).
parent(dan, cat).
parent(cat, ann).
parent(cat, bob).

ancestor(A, D) :- parent(A, D).
ancestor(A, D) :- parent(A, P), ancestor(P, D).

siblings(A, B) :- dif(A, B), parent(P, A), parent(P, B).

joined([], Ys, Ys).
joined([X|Xs], Ys, [X|Zs]) :- joined(Xs, Ys, Zs).

size([], 0).
size([_|Xs], N) :- size(Xs, N0), N is N0 + 1.
