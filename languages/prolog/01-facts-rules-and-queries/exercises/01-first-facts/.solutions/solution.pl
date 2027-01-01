:- module(a01_first_facts, [teaches/2]).

% The order of these facts only decides which answer comes first.

% teaches(Teacher, Course): Teacher teaches Course.
teaches(ada, logic).
teaches(grace, compilers).
teaches(grace, networks).
teaches(alan, logic).
teaches(alan, chess).

% A fact can have a hole, and then it's true for everything. Your Clojure engine could only match a
% pattern with a hole against a fact without one. Here both sides can have them.
teaches(kurt, _).
