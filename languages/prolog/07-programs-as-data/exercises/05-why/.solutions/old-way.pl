:- module(a07_why, [why/3, rests_on/2]).
:- use_module(exercise(07/02)).

% The old way: run it, and log every goal when it's called.
why(Module, Goal, because(Goal, Log)) :-
    nb_setval(log, []),
    run(Module, Goal),
    nb_getval(log, Backward), reverse(Backward, [_|Goals]),
    findall(because(G, []), member(G, Goals), Log).

run(_, true).
run(Module, (A, B)) :- run(Module, A), run(Module, B).
run(Module, Goal) :-
    \+ built_in(Goal), \+ Goal = true, \+ Goal = (_, _), log(Goal), rule(Module, Goal, Body),
    run(Module, Body).
run(_, Goal) :- built_in(Goal), log(Goal), call(Goal).

log(Goal) :- nb_getval(log, Goals), nb_setval(log, [Goal|Goals]).

rests_on(because(Goal, []), Goal).
rests_on(because(_, Proofs), Goal) :- member(Proof, Proofs), rests_on(Proof, Goal).
