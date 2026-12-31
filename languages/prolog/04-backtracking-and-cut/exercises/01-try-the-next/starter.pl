:- module(a04_try_the_next, [triple/4]).

% triple(+Max, ?A, ?B, ?C): A*A + B*B = C*C, with A < B and C at most Max.
triple(Max, A, B, C) :-
    between(1, Max, A),
    % TASK: B is one of the numbers from A to Max.
    ___,
    % TASK: C is one of the numbers from B to Max.
    ___,
    % TASK: the test.
    ___.
