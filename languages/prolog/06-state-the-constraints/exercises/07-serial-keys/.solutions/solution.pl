:- module(a06_serial_keys, [key/1]).

:- use_module(library(clpfd)).

% The conditions are in the order of the C function. The loop became two statements about the
% whole list.

% key(?Digits): the function in PROBLEM.md accepts these ten digits.
key(Digits) :-
    Digits = [K0, K1, _, _, K4, K5, _, _, _, K9],
    Digits ins 0..9,
    K0 #= K1 + 7,
    K9 #= K0 - 5,
    K4 * K5 #= 42,
    sum(Digits, #=, 48),
    scalar_product([1, 2, 3, 4, 5, 6, 7, 8, 9, 10], Digits, #=, Mix),
    Mix mod 97 #= 11,
    label(Digits).
