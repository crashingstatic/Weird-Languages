:- module(a07_why, [why/3, rests_on/2]).
:- use_module(exercise(07/02)).

% why(+Module, ?Goal, -Proof): Proof is because(Goal, Proofs).
why(Module, Goal, because(Goal, Proofs)) :- rule(Module, Goal, Body), reasons(Module, Body, Proofs).
why(_, Goal, because(Goal, [])) :- built_in(Goal), call(Goal).

% reasons(+Module, +Body, -Proofs): one proof for each goal in Body
reasons(_, true, []).
reasons(Module, (A, B), [Proof|Proofs]) :- why(Module, A, Proof), reasons(Module, B, Proofs).
reasons(Module, Goal, [Proof]) :- why(Module, Goal, Proof).

% rests_on(+Proof, ?Goal)
rests_on(because(Goal, []), Goal).
rests_on(because(_, Proofs), Goal) :- member(Proof, Proofs), rests_on(Proof, Goal).
