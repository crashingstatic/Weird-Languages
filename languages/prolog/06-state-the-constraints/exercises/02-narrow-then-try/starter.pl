:- module(a06_narrow_then_try, [puzzle/1, solved/1]).

:- use_module(library(clpfd)).

% puzzle(?Letters): what must be true
% TASK: the sum is right, but something is missing.
puzzle([S,E,N,D,M,O,R,Y]) :-
    Letters = [S,E,N,D,M,O,R,Y],
    Letters ins 0..9,
    1000*S + 100*E + 10*N + D + 1000*M + 100*O + 10*R + E #=
        10000*M + 1000*O + 100*N + 10*E + Y.

% solved(?Letters)
solved(Letters) :- puzzle(Letters), label(Letters).
