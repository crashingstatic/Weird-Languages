:- module(capstone_time, [schedule/4, attack/3]).
:- use_module(library(clpfd)).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/5)).
:- use_module(exercise(capstone/6)).

% schedule(+Settings, +Last, ?Play, -Times): Times are all times in Play that matter, with
%   constraints on them, but without a choice yet. The clock runs from 0 to Last.
% attack(+Protocol, +Claim, -Play): Play breaks Claim, and its times are numbers.
%
% TASK: write schedule(Settings, Last, Play, Times) and attack(Protocol, Claim, Play).
