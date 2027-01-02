:- module(a04_try_the_next, [triple/3]).

% triple(?A, ?B, ?C): A*A + B*B = C*C, with A < B
triple(A, B, C) :-
    % TASK: which of the three can you afford to choose first?
    between(1, inf, ___),
    % TASK: the other two, and a test.
    ___.
