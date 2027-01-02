:- module(a07_find_the_wrong_rule, [culprit/4]).
:- use_module(exercise(07/05)).

:- meta_predicate culprit(+, +, 1, -).

% The old way: an assertion at the end. The wrong answer came out of this rule, so look here.
culprit(Module, Goal, Judge, Step) :-
    once(why(Module, Goal, because(Goal, Proofs))),
    \+ call(Judge, Goal),
    findall(G, member(because(G, _), Proofs), Conditions),
    Step = Goal-Conditions.
