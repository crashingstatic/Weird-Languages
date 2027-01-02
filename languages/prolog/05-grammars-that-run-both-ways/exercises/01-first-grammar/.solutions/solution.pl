:- module(a05_first_grammar, [greeting//1]).

greeting(hi(Who)) --> [hello], person(Who).
greeting(good(Time, Who)) --> [good], time(Time), person(Who).

time(morning) --> [morning].
time(evening) --> [evening].

person(ann) --> [ann].
person(bob) --> [bob].
person(everyone) --> [all, of, you].
