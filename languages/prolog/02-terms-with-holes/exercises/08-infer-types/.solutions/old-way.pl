:- module(a02_infer_types, [type_of/2]).

% The old way: work out the type of each part first, and calculate the type of the whole from
% those. A function's type is known once we see its argument.
type_of(Program, Type) :- type_in(none, Program, Type).

type_in(_, num(_), int).
type_in(Scope, var(Name), Type) :- in_scope(Scope, Name, Type).
type_in(Scope, call(fun(Name, Body), Argument), B) :-
    type_in(Scope, Argument, A), type_in(known(Name, A, Scope), Body, B).

in_scope(known(Name, Type, _), Name, Type).
in_scope(known(Other, _, Outer), Name, Type) :- dif(Name, Other), in_scope(Outer, Name, Type).
