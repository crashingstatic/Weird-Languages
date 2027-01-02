:- module(a04_try_the_next, [triple/3]).

% An endless choice is fine if what comes after it always ends. For a given C there are only so many
% pairs to try, so Prolog always gets back to the next C. With A or B first and C last, it wouldn't.

% triple(?A, ?B, ?C): A*A + B*B = C*C, with A < B
triple(A, B, C) :-
    between(1, inf, C),
    between(1, C, B),
    between(1, B, A),
    A*A + B*B =:= C*C.
