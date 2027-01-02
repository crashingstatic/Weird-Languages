:- module(a07_unused_rules, [unused/3]).
:- use_module(exercise(07/02)).
:- use_module(exercise(07/05)).

% rule_in(+Module, -Rule): Rule is one of the rules in Module, as Head-Body. No facts.
rule_in(Module, Head-Body) :-
    current_predicate(_, Module:Head), \+ predicate_property(Module:Head, imported_from(_)),
    rule(Module, Head, Body), \+ Body = true.

% unused(+Module, +Goals, -Rule)
unused(Module, Goals, Rule) :-
    findall(Step, ( member(Goal, Goals), why(Module, Goal, Proof), step_in(Proof, Step) ), Steps),
    rule_in(Module, Rule),
    \+ member(Rule, Steps).

% step_in(+Proof, -Step): Step is the rule that was used somewhere in Proof, with everything
% filled in.
step_in(because(Goal, Proofs), Goal-Body) :- body(Proofs, Body).
step_in(because(_, Proofs), Step) :- member(Proof, Proofs), step_in(Proof, Step).

% body(+Proofs, -Body): the goals that were proven, joined by commas
body([because(Goal, _)], Goal).
body([because(Goal, _), Proof|Proofs], (Goal, Body)) :- body([Proof|Proofs], Body).
