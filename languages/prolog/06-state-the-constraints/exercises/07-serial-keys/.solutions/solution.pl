:- module(a06_serial_keys, [key/1]).

:- use_module(library(clpfd)).

key(Digits) :-
    Digits = [K0, K1, _, _, K4, K5, _, _, _, K9],
    Digits ins 0..9,
    K0 #= K1 + 7,
    K9 #= K0 - 5,
    K4 * K5 #= 42,
    after(Digits, 0, 0, 48, 11),
    label(Digits).

% after(?Digits, ?Sum0, ?Mix0, ?Sum, ?Mix): over these digits, the loop takes `sum` from Sum0 to
% Sum, and `mix` from Mix0 to Mix. Each round has its own two numbers, and a fact ties them to the
% last two.
after([], Sum, Mix, Sum, Mix).
after([K|Ks], Sum0, Mix0, Sum, Mix) :-
    Sum1 #= Sum0 + K,
    Mix1 #= (Mix0 * 7 + K) mod 97,
    after(Ks, Sum1, Mix1, Sum, Mix).
