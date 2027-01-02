:- module(a07_programs_from_types, [program_for/3]).

% The old way: make programs, and check the type of each.
program_for(Max, Type, Program) :-
    between(1, Max, Uses), any(Uses, 0, 0, Program), once(type_in([], Program, Type)).

% any program with this many uses, and up to three functions in a row
any(N0, N, Depth, Program) :-
    some_funs(3, Depth, Depth1, Program, Body), simple(N0, N, Depth1, Body).

some_funs(_, Depth, Depth, Body, Body).
some_funs(K, Depth0, Depth, fun(Name, Program), Body) :-
    K > 0, K1 is K - 1, Depth1 is Depth0 + 1, atom_concat(x, Depth1, Name),
    some_funs(K1, Depth1, Depth, Program, Body).

simple(N0, N, Depth, var(Name)) :-
    N0 > 0, N is N0 - 1, between(1, Depth, I), atom_concat(x, I, Name).
simple(N0, N, Depth, first(P)) :-
    N0 > 0, N1 is N0 - 1, N is N1, between(1, Depth, I), atom_concat(x, I, Name), P = var(Name).
simple(N0, N, Depth, second(P)) :-
    N0 > 0, N1 is N0 - 1, N is N1, between(1, Depth, I), atom_concat(x, I, Name), P = var(Name).
simple(N0, N, Depth, call(F, X)) :-
    N0 > 1, between(1, N0, K), K < N0, N1 is N0 - K, simple(K, 0, Depth, F), any(N1, N, Depth, X).
simple(N0, N, Depth, pair(X, Y)) :-
    N0 > 1, between(1, N0, K), K < N0, N1 is N0 - K, any(K, 0, Depth, X), any(N1, N, Depth, Y).

type_in(Scope, var(Name), Type) :-
    once(member(Name-Type0, Scope)), unify_with_occurs_check(Type0, Type).
type_in(Scope, fun(Name, Body), (A -> B)) :- type_in([Name-A|Scope], Body, B).
type_in(Scope, call(F, X), B) :- type_in(Scope, F, (A -> B)), type_in(Scope, X, A).
type_in(Scope, pair(X, Y), both(A, B)) :- type_in(Scope, X, A), type_in(Scope, Y, B).
type_in(Scope, first(P), A) :- type_in(Scope, P, both(A, _)).
type_in(Scope, second(P), B) :- type_in(Scope, P, both(_, B)).
