:- use_module(exercise(07/10)).
:- use_module(programs, []).

question("What do you get if the order is right?",
         solve_waiting(programs, [Price is 100, Tax is Price // 5, Total is Price + Tax], W),
         bag(Total/W, [120/[]])).
question("What do you get if it's the other way around?",
         solve_waiting(programs, [Total is Price + Tax, Tax is Price // 5, Price is 100], W),
         bag(Total/W, [120/[]])).
question("What's left if nobody knows the price?",
         solve_waiting(programs, [T is P + 1, 2 is 1 + 1], W), bag(W, [[_ is _ + 1]])).
question("Can Eve make a pair of na and alice?",
         solve_waiting(programs, [can_make(pair(na, alice))], W), bag(W, [[]])).
question("Can she make nb?", solve_waiting(programs, [can_make(nb)], _), no).
question("Can she send on the locked box, together with na?",
         solve_waiting(programs, [can_make(pair(na, enc(nb, kab)))], W), bag(W, [[]])).
question("What's left for a pair of na and something?",
         solve_waiting(programs, [can_make(pair(na, X))], W), bag(W, [[can_make(X)]])).
question("What if we find out later that it's nb?",
         solve_waiting(programs, [can_make(X), can_make(na), X = nb], _), no).
question("What if we find out that it's a pair with a hole?",
         solve_waiting(programs, [can_make(X), can_make(na), X = pair(bob, Y)], W),
         bag(W, [[can_make(Y)]])).
