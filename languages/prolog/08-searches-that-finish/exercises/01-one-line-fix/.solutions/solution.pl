:- module(a08_one_line_fix, [reachable/2, same_group/2]).

:- table reachable/2, same_group/2.

train(paris, lyon).
train(lyon, milan).
train(milan, paris).
train(milan, rome).
train(oslo, bergen).

% reachable(?From, ?To)
reachable(A, C) :- reachable(A, B), train(B, C).
reachable(A, B) :- train(A, B).

friends(ann, bob).
friends(cat, bob).
friends(dan, eve).

% same_group(?A, ?B)
same_group(A, B) :- friends(A, B).
same_group(A, B) :- same_group(B, A).
same_group(A, C) :- same_group(A, B), same_group(B, C).
