:- module(a07_limit_the_depth, [solve_within/3]).
:- use_module(exercise(07/02)).

% The old way: a budget. Each use of a rule costs one step, and when there are none left, stop.
solve_within(Steps, Module, Goal) :- run(Module, Goal, Steps, _).

run(_, true, N, N).
run(Module, (A, B), N0, N) :- run(Module, A, N0, N1), run(Module, B, N1, N).
run(Module, Goal, N0, N) :-
    N0 > 0, N1 is N0 - 1,
    rule(Module, Goal, Body),
    run(Module, Body, N1, N).
run(_, Goal, N, N) :- built_in(Goal), call(Goal).
