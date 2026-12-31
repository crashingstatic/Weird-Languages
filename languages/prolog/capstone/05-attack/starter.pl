:- module(capstone_attack, [play/2, learned/2]).
:- use_module(exercise(03/10), [next_step/3]).
:- use_module(exercise(04/08), [shortest/3]).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/3)).
:- use_module(exercise(capstone/4)).

% play(+Protocol, -Play): Play is play(Roles, Trace, Left, Waiting), as in ../plays.pl. Plays with
%   fewer accepted messages come first.
% learned(+Claim, +Play): Claim is secret(N, Player), and Eve knows that value of N.
%
% TASK: write play(Protocol, Play) and learned(Claim, Play).
