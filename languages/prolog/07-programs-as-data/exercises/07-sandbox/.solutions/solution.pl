:- module(a07_sandbox, [safe_call/2]).

% Goal is known by the time we choose a rule, since the first one catches the holes. So the cuts
% are green.

% safe_call(+Allowed, +Goal)
safe_call(_, Goal) :- var(Goal), !, throw(error(instantiation_error, safe_call/2)).
safe_call(_, true) :- !.
safe_call(Allowed, (A, B)) :- !, safe_call(Allowed, A), safe_call(Allowed, B).
safe_call(Allowed, (A ; B)) :- !, ( safe_call(Allowed, A) ; safe_call(Allowed, B) ).
safe_call(Allowed, \+ A) :- !, \+ safe_call(Allowed, A).
safe_call(Allowed, call(A)) :- !, safe_call(Allowed, A).
safe_call(Allowed, Goal) :-
    Goal =.. [Name|Args], length(Args, N),
    (   member(Name/N, Allowed) -> call(Goal)
    ;   throw(not_allowed(Name/N)) ).
