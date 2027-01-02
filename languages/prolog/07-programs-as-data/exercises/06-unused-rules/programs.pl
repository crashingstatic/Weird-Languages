:- module(programs, []).
% Who may do what with which document?

may(Who, read, Doc) :- in_group(Who, Group), shared_with(Doc, Group).
may(Who, _, Doc) :- owns(Who, Doc).
may(Who, read, Doc) :- guest(Who), public(Doc).
may(Who, _, Doc) :- contractor(Who), project(Doc, apollo).
may(Who, approve, Doc) :- manager(Who), report(Doc).

in_group(Who, everyone) :- employee(Who).
in_group(ann, finance).
in_group(bob, sales).

employee(ann).   employee(bob).   employee(cat).
guest(gus).      contractor(dora).   manager(cat).

owns(ann, budget).    owns(bob, offer).

shared_with(budget, finance).
shared_with(manual, everyone).

public(manual).
project(rocket, apollo).
report(budget).
