:- module(capstone_wait, [possible/2]).
:- use_module(exercise(07/10)).

% From here on, X = f(X) fails, instead of making a term without an end.
:- set_prolog_flag(occurs_check, true).

% possible(+Goals, -Waiting): each goal is make(Message, Pieces), with the Pieces from milestone 3.
% Waiting are the goals that are still open.
%
% TASK: write possible(Goals, Waiting), and the rules for make(Message, Pieces) and
% waits_for(Goal, X), for solve_waiting to use.

% has(+Pieces, ?Message): given. The = matters. solve_waiting finds rules with `clause`, and that
% doesn't look out for terms without an end, but = does.
has([X|_], M) :- X = M.
has([_|Pieces], M) :- has(Pieces, M).
