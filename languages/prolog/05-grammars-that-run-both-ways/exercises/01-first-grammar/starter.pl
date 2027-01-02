:- module(a05_first_grammar, [greeting//1]).

greeting(hi(Who)) --> [hello], person(Who).
% TASK: the other greetings from the table in PROBLEM.md.

person(ann) --> [ann].
person(bob) --> [bob].
