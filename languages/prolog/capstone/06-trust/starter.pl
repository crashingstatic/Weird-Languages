:- module(capstone_trust, [fooled/2]).
:- use_module(exercise(02/07), [same_description/2]).
:- use_module(exercise(capstone/plays)).

% fooled(+Claim, +Play): Claim is trusts(Me, You, N), and it's wrong in this Play.
%
% TASK: write fooled(Claim, Play).
