:- module(a06_check_digit, [valid/1, unnoticed/2]).

:- use_module(library(clpfd)).

% valid(?Digits)
valid(Digits) :-
    Digits ins 0..9,
    reverse(Digits, FromRight),
    added_up(FromRight, Total),
    % TASK: the total ends with 0.
    ___.

% added_up(?Digits, ?Total): Digits starts at the right end of the number.
added_up([], 0).
added_up([D], D).
added_up([D1, D2|Ds], Total) :-
    Twice #= 2 * D2,
    % TASK: add up the two digits of Twice.
    Counts #= ___,
    % TASK: the total is D1, and what D2 counts, and the rest.
    Total #= ___,
    added_up(Ds, Rest).

% unnoticed(?A, ?B)
unnoticed(_A, _B) :- ___.
