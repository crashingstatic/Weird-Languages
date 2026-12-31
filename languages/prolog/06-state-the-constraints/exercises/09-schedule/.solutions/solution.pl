:- module(a06_schedule, [plan/4]).

:- use_module(library(clpfd)).

% A job is job(Name, Hours, After).

% plan(+Jobs, +Machines, ?Starts, ?End)
plan(Jobs, Machines, Starts, End) :-
    findall(Hours, member(job(_, Hours, _), Jobs), AllHours), sum_list(AllHours, Latest),
    End in 0..Latest,
    tasks(Jobs, End, Starts, Tasks, Times),
    in_order(Jobs, Jobs, Starts),
    cumulative(Tasks, [limit(Machines)]),
    labeling([min(End)], [End|Times]).

% Each job starts at 0 or later, and is done by the End.
tasks([], _, [], [], []).
tasks([job(Name, Hours, _)|Jobs], End, [Name-Start|Starts],
      [task(Start, Hours, Stop, 1, _)|Tasks], [Start|Times]) :-
    Start #>= 0, Stop #= Start + Hours, Stop #=< End,
    tasks(Jobs, End, Starts, Tasks, Times).

% Each job starts after the ones that it needs.
in_order([], _, _).
in_order([job(Name, _, After)|Jobs], All, Starts) :-
    member(Name-Start, Starts),
    all_done(After, All, Starts, Start),
    in_order(Jobs, All, Starts).

all_done([], _, _, _).
all_done([Name|Names], All, Starts, Start) :-
    member(job(Name, Hours, _), All), member(Name-Earlier, Starts),
    Start #>= Earlier + Hours,
    all_done(Names, All, Starts, Start).
