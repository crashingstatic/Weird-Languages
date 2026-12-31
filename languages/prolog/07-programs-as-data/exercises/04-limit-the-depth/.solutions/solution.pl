:- module(a07_limit_the_depth, [solve_within/3]).
:- use_module(exercise(07/02)).

% solve_within(+Depth, +Module, ?Goal)
solve_within(_, _, true).
solve_within(Depth, Module, (A, B)) :-
    solve_within(Depth, Module, A), solve_within(Depth, Module, B).
solve_within(Depth, Module, Goal) :-
    Depth > 0, Next is Depth - 1,
    rule(Module, Goal, Body),
    solve_within(Next, Module, Body).
solve_within(_, _, Goal) :- built_in(Goal), call(Goal).
