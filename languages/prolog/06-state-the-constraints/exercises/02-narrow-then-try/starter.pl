:- module(a06_narrow_then_try, [puzzle/1, solved/1]).

:- use_module(library(clpfd)).

% puzzle(?Letters): what must be true
puzzle([S,E,N,D,M,O,R,Y]) :-
    Letters = [S,E,N,D,M,O,R,Y],
    Letters ins 0..9,
    % TASK: different letters are different digits.
    ___,
    % TASK: S and M aren't 0.
    ___,
    % TASK: the sum. The second and third number work like the first.
    1000*S + 100*E + 10*N + D + ___ #= ___.

% solved(?Letters)
solved(Letters) :- puzzle(Letters), label(Letters).
