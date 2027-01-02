:- module(programs, [start/2, step/4, inside/3]).
% Three locks. Each thread runs its lines from 1 to the last, and starts again.
% It's inside while it's at the last line.

% In C, for thread `me`:
%   naive:     1  while (door) {}
%              2  door = 1;
%              3  (inside) door = 0;
%   peterson:  1  flag[me] = 1;
%              2  turn = other;
%              3  while (flag[other] && turn == other) {}
%              4  (inside) flag[me] = 0;
%   hurried:   the same as peterson, with lines 1 and 2 swapped
line(naive, 1, _, _, wait([door = 0])).
line(naive, 2, _, _, set(door, 1)).
line(naive, 3, _, _, set(door, 0)).
line(peterson, 1, Me, _, set(flag(Me), 1)).
line(peterson, 2, _, Other, set(turn, Other)).
line(peterson, 3, Me, Other, wait([flag(Other) = 0, turn = Me])).      % until one of these is true
line(peterson, 4, Me, _, set(flag(Me), 0)).
line(hurried, 1, _, Other, set(turn, Other)).
line(hurried, 2, Me, _, set(flag(Me), 1)).
line(hurried, 3, Me, Other, wait([flag(Other) = 0, turn = Me])).
line(hurried, 4, Me, _, set(flag(Me), 0)).

last_line(naive, 3).
last_line(peterson, 4).
last_line(hurried, 4).

% A state is state(Line1, Line2, Memory).
start(naive, state(1, 1, [door = 0])).
start(peterson, state(1, 1, [flag(1) = 0, flag(2) = 0, turn = 1])).
start(hurried, state(1, 1, [flag(1) = 0, flag(2) = 0, turn = 1])).

step(Lock, 1, state(A0, B, M0), state(A, B, M)) :-
    line(Lock, A0, 1, 2, Do), run(Do, M0, M), next(Lock, A0, A).
step(Lock, 2, state(A, B0, M0), state(A, B, M)) :-
    line(Lock, B0, 2, 1, Do), run(Do, M0, M), next(Lock, B0, B).

run(set(Var, Value), M0, M) :- select(Var = _, M0, Var = Value, M).
run(wait(Conditions), M, M) :- once(( member(C, Conditions), member(C, M) )).

next(Lock, N0, N) :- ( last_line(Lock, N0) -> N = 1 ; N is N0 + 1 ).

inside(Lock, 1, state(N, _, _)) :- last_line(Lock, N).
inside(Lock, 2, state(_, N, _)) :- last_line(Lock, N).
