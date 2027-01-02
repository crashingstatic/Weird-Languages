:- module(capstone_explain, [explain/3, real/2, slowly/2, disagreement/4]).
:- use_module(exercise(07/05), [why/3, rests_on/2]).
:- use_module(exercise(08/09), [counterexample/5]).
:- use_module(exercise(08/10), [break_in/4]).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/3)).
:- use_module(exercise(capstone/4), []).

:- meta_predicate disagreement(3, +, +, -).

% explain(+Play, ?N, -Sources): item N of the trace is a message that someone accepts. Sources is a
%   list of Piece-K: Eve used Piece, and could read it since item K.
% real(+Claim, +Play): Play works without any holes, step by step.
% slowly(+Claim, +Steps): the attacker from 08/10 breaks Claim, which is secret(N, Player).
% disagreement(:Tool, +Claim, +Items, -Steps): Steps are at most 3 of the Items. Either the Tool says
%   that Claim is broken, or `slowly` does, but not both. Tool is called like attack/3.
%
% TASK: write explain(Play, N, Sources), real(Claim, Play), slowly(Claim, Steps) and
% disagreement(Tool, Claim, Items, Steps).
