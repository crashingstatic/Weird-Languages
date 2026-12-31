:- module(a06_serial_keys, [key/1]).

:- use_module(library(clpfd)).

% The old way: go through all keys, and check each one.
key(Digits) :- length(Digits, 10), maplist(between(0, 9), Digits), valid(Digits).

valid(Digits) :-
    Digits = [K0, K1, _, _, K4, K5, _, _, _, K9],
    sum_list(Digits, 48),
    K0 =:= K1 + 7, K9 =:= K0 - 5, K4 * K5 =:= 42,
    mix(Digits, 1, 0, Mix), Mix mod 97 =:= 11.

mix([], _, Mix, Mix).
mix([K|Ks], I, Mix0, Mix) :- Mix1 is Mix0 + I * K, I1 is I + 1, mix(Ks, I1, Mix1, Mix).
