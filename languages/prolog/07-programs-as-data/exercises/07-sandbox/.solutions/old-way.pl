:- module(a07_sandbox, [safe_call/2]).

% The old way: check the whole question first, and then run it.
safe_call(Allowed, Goal) :- check(Allowed, Goal), call(Goal).

check(_, Goal) :- var(Goal), !.                 % nothing to see here
check(_, true) :- !.
check(Allowed, (A, B)) :- !, check(Allowed, A), check(Allowed, B).
check(Allowed, (A ; B)) :- !, check(Allowed, A), check(Allowed, B).
check(Allowed, \+ A) :- !, check(Allowed, A).
check(Allowed, call(A)) :- !, check(Allowed, A).
check(Allowed, Goal) :-
    Goal =.. [Name|Args], length(Args, N),
    (   member(Name/N, Allowed) -> true
    ;   throw(not_allowed(Name/N)) ).
