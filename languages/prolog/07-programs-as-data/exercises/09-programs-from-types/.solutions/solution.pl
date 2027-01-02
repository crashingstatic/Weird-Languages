:- module(a07_programs_from_types, [program_for/3]).

% program_for(+Max, +Type, ?Program): with 1 use of a variable, then with 2, and so on
program_for(Max, Type, Program) :- between(1, Max, Uses), make(Type, [], Uses, 0, Program).

% make(+Type, +Scope, +Uses0, ?Uses, ?Program): the shape of the type says what to do. Scope has
% Name-Type for each variable. Uses is what's left of Uses0.
make((A -> B), Scope, N0, N, fun(Name, Body)) :-
    new_name(Scope, Name), make(B, [Name-A|Scope], N0, N, Body).
make(both(A, B), Scope, N0, N, pair(X, Y)) :-
    make(A, Scope, N0, N1, X), make(B, Scope, N1, N, Y).
make(Type, Scope, N0, N, Program) :-
    atom(Type),
    N0 > 0, N1 is N0 - 1,
    member(Name-Have, Scope), get(Have, var(Name), Type, Scope, N1, N, Program).

% get(+Have, +Value, +Want, ...): we have a Value of type Have. Program gets something of type
% Want out of it.
get(Type, Value, Type, _, N, N, Value).
get((A -> B), F, Want, Scope, N0, N, Program) :-
    make(A, Scope, N0, N1, X), get(B, call(F, X), Want, Scope, N1, N, Program).
get(both(A, _), P, Want, Scope, N0, N, Program) :- get(A, first(P), Want, Scope, N0, N, Program).
get(both(_, B), P, Want, Scope, N0, N, Program) :- get(B, second(P), Want, Scope, N0, N, Program).

new_name(Scope, Name) :- length(Scope, N0), N is N0 + 1, atom_concat(x, N, Name).
