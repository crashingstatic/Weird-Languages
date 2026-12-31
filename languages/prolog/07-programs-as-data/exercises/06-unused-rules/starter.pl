:- module(a07_unused_rules, [unused/3]).
:- use_module(exercise(07/02)).
:- use_module(exercise(07/05)).

% rule_in(+Module, -Rule): Rule is one of the rules in Module, as Head-Body. No facts.
rule_in(Module, Head-Body) :-
    current_predicate(_, Module:Head), \+ predicate_property(Module:Head, imported_from(_)),
    rule(Module, Head, Body), \+ Body = true.

% unused(+Module, +Goals, -Rule)
unused(_Module, _Goals, _Rule) :- ___.
