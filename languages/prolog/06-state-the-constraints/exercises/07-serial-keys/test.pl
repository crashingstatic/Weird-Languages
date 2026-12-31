:- use_module(exercise(06/07)).

% The C function again, to check what key/1 finds.
accepted(Digits) :-
    Digits = [K0, K1, _, _, K4, K5, _, _, _, K9], length(Digits, 10),
    K0 =:= K1 + 7, K9 =:= K0 - 5, K4 * K5 =:= 42, sum_list(Digits, 48),
    findall(P, ( nth1(I, Digits, K), P is I * K ), Ps), sum_list(Ps, Mix), Mix mod 97 =:= 11.

question("Is 9299670114 a valid key?", key([9, 2, 9, 9, 6, 7, 0, 1, 1, 4]), yes).
question("Is 1234567890 a valid key?", key([1, 2, 3, 4, 5, 6, 7, 8, 9, 0]), no).
question("Which digit is missing in 9299670X14?", key([9, 2, 9, 9, 6, 7, 0, X, 1, 4]), bag(X, [1])).
question("Can you find a key?", ( once(key(Digits)), accepted(Digits) ), work(5000000, yes)).
question("Which keys begin with 9299?", key([9, 2, 9, 9|Rest]),
         work(5000000, bag(Rest, [[6, 7, 0, 1, 1, 4], [7, 6, 0, 0, 2, 4]]))).
question("Is there a key that begins with 8?", key([8|_]), work(10000000, no)).
