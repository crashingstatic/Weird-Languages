:- module(programs, []).
% What can Eve make from alice, bob, na and a locked box?

% waits_for(Goal, X): Goal has to wait while X is a hole.
waits_for(can_make(Message), Message).
waits_for(_ is Formula, X) :- term_variables(Formula, Xs), member(X, Xs).

can_make(pair(X, Y)) :- can_make(X), can_make(Y).
can_make(enc(X, Key)) :- can_make(X), can_make(Key).
can_make(Message) :- has(Message).

has(alice).
has(bob).
has(na).
has(enc(nb, kab)).
