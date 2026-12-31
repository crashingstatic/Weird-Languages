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

% can_read(?User, ?File): User may read File.
can_read(_User, _File) :- ___.
