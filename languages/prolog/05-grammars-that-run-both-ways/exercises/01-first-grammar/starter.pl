:- module(a05_first_grammar, [greeting//1]).

greeting(hi(Who)) --> [hello], person(Who).
% TASK: "good", a time, and a person. The meaning is good(Time, Who).
greeting(good(Time, Who)) --> ___.

% TASK: the time can be morning or evening. Its meaning is the word itself.
time(morning) --> ___.
time(evening) --> ___.

person(ann) --> [ann].
person(bob) --> [bob].
% TASK: "all of you"
person(everyone) --> ___.
