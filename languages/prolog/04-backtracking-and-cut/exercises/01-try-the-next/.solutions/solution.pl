:- module(a04_try_the_next, [triple/4]).

% The test comes last because it needs all three numbers. When it fails, Prolog goes back to the
% newest choice, which is C.

% triple(+Max, ?A, ?B, ?C): A*A + B*B = C*C, with A < B and C at most Max.
triple(Max, A, B, C) :-
    between(1, Max, A),
    between(A, Max, B),
    between(B, Max, C),
    A*A + B*B =:= C*C.
