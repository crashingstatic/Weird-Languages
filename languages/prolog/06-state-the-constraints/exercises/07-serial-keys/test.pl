:- use_module(exercise(06/07)).

% The C function again, to check what key/1 finds. The loop multiplies each digit by 7, once for
% every digit that comes after it.
accepted(Digits) :-
    Digits = [K0, K1, _, _, K4, K5, _, _, _, K9], length(Digits, 10),
    K0 =:= K1 + 7, K9 =:= K0 - 5, K4 * K5 =:= 42, sum_list(Digits, 48),
    findall(P, ( nth0(I, Digits, K), P is K * 7 ** (9 - I) ), Ps), sum_list(Ps, Mix),
    Mix mod 97 =:= 11.

question("Is 7015673982 a valid key?", key([7, 0, 1, 5, 6, 7, 3, 9, 8, 2]), yes).
question("Is 1234567890 a valid key?", key([1, 2, 3, 4, 5, 6, 7, 8, 9, 0]), no).
question("Which digit is missing in 7015673X82?", key([7, 0, 1, 5, 6, 7, 3, X, 8, 2]), bag(X, [9])).
question("Can you find a key?", ( once(key(Digits)), accepted(Digits) ), work(5000000, yes)).
question("Which keys begin with 7015?", key([7, 0, 1, 5|Rest]),
         work(5000000, bag(Rest, [[6, 7, 3, 9, 8, 2], [7, 6, 9, 6, 5, 2]]))).
question("Is there a key that begins with 7001?", key([7, 0, 0, 1|_]), work(5000000, no)).
