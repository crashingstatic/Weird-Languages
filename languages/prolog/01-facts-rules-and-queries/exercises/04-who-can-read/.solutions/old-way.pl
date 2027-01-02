:- module(a01_who_can_read, [can_read/2]).

user(ann).
user(bob).
user(cat).

owner(plan, ann).
owner(diary, bob).

in_group(ann, staff).
in_group(bob, staff).
in_group(bob, admins).

shared_with(roster, staff).
shared_with(passwords, admins).

public(menu).

% The old way: look at each record, and compare its fields with the arguments.
% `==` asks whether two things are the same already. It never fills a hole.
can_read(User, File) :- owner(F, U), F == File, U == User.
can_read(User, File) :- in_group(U, G1), U == User, shared_with(F, G2), F == File, G1 == G2.
can_read(User, File) :- public(F), F == File, user(U), U == User.
