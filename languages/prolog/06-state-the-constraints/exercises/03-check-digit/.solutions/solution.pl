:- module(a06_check_digit, [valid/1, unnoticed/2]).

:- use_module(library(clpfd)).

% valid(?Digits)
valid(Digits) :-
    Digits ins 0..9,
    reverse(Digits, FromRight),
    added_up(FromRight, Total),
    Total mod 10 #= 0.

% added_up(?Digits, ?Total): Digits starts at the right end of the number.
added_up([], 0).
added_up([D], D).
added_up([D1, D2|Ds], Total) :-
    Twice #= 2 * D2,
    Counts #= Twice // 10 + Twice mod 10,
    Total #= D1 + Counts + Rest,
    added_up(Ds, Rest).

% unnoticed(?A, ?B): the same C makes both numbers valid. Three digits are enough, because the
% others count the same before and after the swap.
unnoticed(A, B) :- A #< B, valid([A, B, C]), valid([B, A, C]), label([A, B, C]).
