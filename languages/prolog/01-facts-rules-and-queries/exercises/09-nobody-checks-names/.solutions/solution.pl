:- module(a01_nobody_checks_names, [problem/1, booking/3, key/2]).

:- dynamic booking/3, key/2.

person(ann).
person(bob).
person(cat).

room(library).
room(lab).

booking(ann, library, monday).
booking(bob, lab, monday).
booking(ann, libary, tuesday).
booking(rob, lab, friday).

key(ann, library).
key(cat, lab).
key(cat, attic).

% Each rule finds a fact first, and only then asks what's missing. The answer is the fact
% itself, because a fact is also a piece of data.
problem(booking(P, R, Day)) :- booking(P, R, Day), \+ person(P).
problem(booking(P, R, Day)) :- booking(P, R, Day), \+ room(R).
problem(key(P, R)) :- key(P, R), \+ person(P).
problem(key(P, R)) :- key(P, R), \+ room(R).
