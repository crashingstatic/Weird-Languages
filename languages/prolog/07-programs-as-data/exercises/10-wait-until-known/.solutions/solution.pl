:- module(a07_wait_until_known, [solve_waiting/3]).
:- use_module(exercise(07/02)).

% The `->` commits to a goal, and not to a rule for it. All goals in the list have to be solved at
% some point, so it doesn't matter which is first. Rules are alternatives, and `step` leaves them
% open.

% solve_waiting(+Module, +Goals, -Waiting)
solve_waiting(Module, Goals, Waiting) :-
    (   select(Goal, Goals, Others), \+ has_to_wait(Module, Goal) ->
        step(Module, Goal, New),
        append(New, Others, Next),
        solve_waiting(Module, Next, Waiting)
    ;   Waiting = Goals ).

has_to_wait(Module, Goal) :- Module:waits_for(Goal, X), var(X).

% step(+Module, +Goal, -New): Goal is true if the New goals are.
step(_, Goal, []) :- built_in(Goal), call(Goal).
step(Module, Goal, New) :- rule(Module, Goal, Body), goals(Body, New).

goals(true, []).
goals((A, B), [A|Goals]) :- goals(B, Goals).
goals(Goal, [Goal]) :- \+ Goal = true, \+ Goal = (_, _).
