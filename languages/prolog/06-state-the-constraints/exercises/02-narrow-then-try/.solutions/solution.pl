:- module(a06_narrow_then_try, [puzzle/1, solved/1]).

:- use_module(library(clpfd)).

% puzzle(?Letters): what must be true. (S #\= 0 could go, because it follows from the rest.)
puzzle([S,E,N,D,M,O,R,Y]) :-
    Letters = [S,E,N,D,M,O,R,Y],
    Letters ins 0..9,
    all_different(Letters),
    S #\= 0, M #\= 0,
    1000*S + 100*E + 10*N + D + 1000*M + 100*O + 10*R + E #=
        10000*M + 1000*O + 100*N + 10*E + Y.

% By the time that `label` starts, three letters are known, and the others have only a few values
% left.

% solved(?Letters)
solved(Letters) :- puzzle(Letters), label(Letters).
