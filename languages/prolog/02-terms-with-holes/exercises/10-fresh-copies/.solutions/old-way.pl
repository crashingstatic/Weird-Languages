:- module(a02_fresh_copies, [new_run/3, new_runs/2, new_runs_with/3, alice_run/3, bob_run/2]).
:- use_module(exercise(02/09)).

% The old way: fill in the template's parameters, and use it.
new_run(script(Id, Steps), Id, Steps).

new_runs(Template, runs(Steps1, Steps2)) :-
    new_run(Template, 1, Steps1), new_run(Template, 2, Steps2).

% Everything is shared already.
new_runs_with(Template, _, Runs) :- new_runs(Template, Runs).

alice_run(Id, Partner, Steps) :- alice(alice, Partner, n(na, Id), Steps).

bob_run(Id, Steps) :- bob(bob, n(nb, Id), Steps).
