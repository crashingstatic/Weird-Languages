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

% Nothing here says which argument is the input, so either one can be a hole.

% can_read(?User, ?File): User may read File.
can_read(User, File) :- owner(File, User).
can_read(User, File) :- in_group(User, Group), shared_with(File, Group).
can_read(User, File) :- public(File), user(User).
