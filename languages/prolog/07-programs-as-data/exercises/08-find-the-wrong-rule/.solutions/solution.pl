:- module(a07_find_the_wrong_rule, [culprit/4]).
:- use_module(exercise(07/05)).

:- meta_predicate culprit(+, +, 1, -), blame(+, 1, -).

% culprit(+Module, +Goal, :Judge, -Step)
culprit(Module, Goal, Judge, Step) :- once(why(Module, Goal, Proof)), blame(Proof, Judge, Step).

% blame(+Proof, :Judge, -Step): the goal of Proof is wrong. Either one of its reasons is wrong as
% well, and we go on there, or this is the step that turned right into wrong.
blame(because(Goal, Proofs), Judge, Step) :-
    (   member(Proof, Proofs), Proof = because(G, _), \+ call(Judge, G) ->
        blame(Proof, Judge, Step)
    ;   findall(G, member(because(G, _), Proofs), Conditions),
        Step = Goal-Conditions ).
