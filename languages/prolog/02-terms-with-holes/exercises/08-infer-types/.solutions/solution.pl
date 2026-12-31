:- module(a02_infer_types, [type_of/2]).

% Programs: num(3), var(x), fun(x, Body), call(F, Argument)
% Types:    int, (A -> B)

type_of(Program, Type) :- type_in(none, Program, Type).

% type_in(+Scope, +Program, ?Type): Scope is known(Name, Type, Outer) or none.
type_in(_, num(_), int).
type_in(Scope, var(Name), Type) :- in_scope(Scope, Name, Type).
% Nobody knows A here. The body will tell us.
type_in(Scope, fun(Name, Body), (A -> B)) :- type_in(known(Name, A, Scope), Body, B).
type_in(Scope, call(F, Argument), B) :- type_in(Scope, F, (A -> B)), type_in(Scope, Argument, A).

% Every use of a variable must agree with the others. This is the only place where a type could
% end up inside itself.
in_scope(known(Name, Type0, _), Name, Type) :- unify_with_occurs_check(Type0, Type).
in_scope(known(Other, _, Outer), Name, Type) :- dif(Name, Other), in_scope(Outer, Name, Type).
