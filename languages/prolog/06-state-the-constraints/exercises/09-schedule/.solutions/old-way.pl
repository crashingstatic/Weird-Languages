:- module(a06_schedule, [plan/4]).

:- use_module(library(clpfd)).

% The old way: give the next job to the machine that's free first.
plan(Jobs, Machines, Starts, End) :-
    length(Free, Machines), maplist(=(0), Free),
    give(Jobs, Free, [], Done), reverse(Done, InOrder),
    findall(Name-Start, member(done(Name, Start, _), InOrder), Starts),
    findall(Stop, member(done(_, _, Stop), InOrder), Stops), max_list(Stops, End).

give([], _, Done, Done).
give([job(Name, Hours, After)|Jobs], Free0, Done0, Done) :-
    msort(Free0, [Machine|Free]),
    findall(Stop, ( member(Other, After), member(done(Other, _, Stop), Done0) ), Stops),
    max_list([Machine|Stops], Start), Stop is Start + Hours,
    give(Jobs, [Stop|Free], [done(Name, Start, Stop)|Done0], Done).
