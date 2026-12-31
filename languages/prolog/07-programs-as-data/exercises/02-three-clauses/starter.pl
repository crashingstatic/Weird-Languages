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
solve(_, true).
% TASK: two goals
solve(Module, (A, B)) :- ___.
% TASK: a goal that has a rule
solve(Module, Goal) :- ___.
solve(_, Goal) :- built_in(Goal), call(Goal).
