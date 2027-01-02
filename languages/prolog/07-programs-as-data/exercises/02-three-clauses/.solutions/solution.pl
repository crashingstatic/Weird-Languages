:- module(a07_three_clauses, [solve/2, rule/3, built_in/1]).

% built_in(?Goal): Goal isn't made of rules, so we ask Prolog itself.
built_in(_ = _).
built_in(dif(_, _)).
built_in(_ is _).
built_in(_ < _).      built_in(_ > _).
built_in(_ =< _).     built_in(_ >= _).
built_in(_ =:= _).    built_in(_ =\= _).

% rule(+Module, +Goal, -Body): there's a rule for Goal in Module, with this Body.
rule(Module, Goal, Body) :-
    \+ built_in(Goal), \+ Goal = true, \+ Goal = (_, _),
    clause(Module:Goal, Body).

% solve(+Module, ?Goal): Goal is true, by the rules in Module.
%
% There's no environment, because Prolog's own holes do its work. `clause` gives you a fresh copy of
% the rule each time, as `copy_term` does in 02/10. So each call has its own variables. Your Datalog
% engine started from the facts and worked forward. This one starts from the question.
solve(_, true).
solve(Module, (A, B)) :- solve(Module, A), solve(Module, B).
% If the body fails, Prolog comes back to `rule` and gets the next one. We don't have to say so.
solve(Module, Goal) :- rule(Module, Goal, Body), solve(Module, Body).
solve(_, Goal) :- built_in(Goal), call(Goal).
