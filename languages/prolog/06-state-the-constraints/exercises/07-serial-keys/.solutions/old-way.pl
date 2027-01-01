:- module(a06_serial_keys, [key/1]).

:- use_module(library(clpfd)).

% The old way: go through all keys, and check each one.
key(Digits) :- length(Digits, 10), maplist(between(0, 9), Digits), valid(Digits).

valid(Digits) :-
    Digits = [K0, K1, _, _, K4, K5, _, _, _, K9],
    K0 =:= K1 + 7, K9 =:= K0 - 5, K4 * K5 =:= 42,
    loop(Digits, 0, 0, 48, 11).

loop([], Sum, Mix, Sum, Mix).
loop([K|Ks], Sum0, Mix0, Sum, Mix) :-
    Sum1 is Sum0 + K, Mix1 is (Mix0 * 7 + K) mod 97, loop(Ks, Sum1, Mix1, Sum, Mix).
