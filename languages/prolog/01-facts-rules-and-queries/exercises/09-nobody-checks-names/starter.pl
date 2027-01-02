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

% TASK: write problem(Fact). It finds each booking or key with a person or a room that doesn't
% exist.
