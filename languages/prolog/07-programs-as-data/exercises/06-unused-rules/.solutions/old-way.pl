:- module(a07_unused_rules, [unused/3]).
:- use_module(exercise(07/02)).
:- use_module(exercise(07/05)).

rule_in(Module, Head-Body) :-
    current_predicate(_, Module:Head), \+ predicate_property(Module:Head, imported_from(_)),
    rule(Module, Head, Body), \+ Body = true.

% The old way: coverage. Mark each rule when it's tried.
unused(Module, Goals, Rule) :-
    nb_setval(tried, []),
    ( member(Goal, Goals), run(Module, Goal), fail ; true ),
    nb_getval(tried, Tried),
    rule_in(Module, Rule),
    \+ ( member(T, Tried), T =@= Rule ).

run(_, true).
run(Module, (A, B)) :- run(Module, A), run(Module, B).
run(Module, Goal) :-
    rule_in(Module, Rule), \+ Rule \= Goal-_,
    nb_getval(tried, Tried), nb_setval(tried, [Rule|Tried]),
    copy_term(Rule, Goal-Body), run(Module, Body).
run(Module, Goal) :- rule(Module, Goal, true).
run(_, Goal) :- built_in(Goal), call(Goal).
