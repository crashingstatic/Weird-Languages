:- module(a02_fresh_copies, [new_run/3, new_runs/2, new_runs_with/3, alice_run/3, bob_run/2]).
:- use_module(exercise(02/09)).

% A template is script(Run, Steps). A secret in it is n(Name, Run).

% The copy has holes of its own. Filling in its Run gives it secrets of its own as well.
new_run(Template, Id, Steps) :- copy_term(Template, script(Id, Steps)).

new_runs(Template, runs(Steps1, Steps2)) :-
    new_run(Template, 1, Steps1), new_run(Template, 2, Steps2).

% What's copied together keeps its shared holes. The copy of Shared is made the same as Shared, and
% that ties each run back to it.
new_runs_with(Template, Shared, runs(Steps1, Steps2)) :-
    copy_term(Shared-Template, Shared-script(1, Steps1)),
    copy_term(Shared-Template, Shared-script(2, Steps2)).

% alice/4 and bob/3 are rules, so they give new holes anyway. Only the secrets need the number.
alice_run(Id, Partner, Steps) :- alice(alice, Partner, n(na, Id), Steps).

bob_run(Id, Steps) :- bob(bob, n(nb, Id), Steps).
