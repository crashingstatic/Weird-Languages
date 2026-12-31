:- use_module(exercise(06/08)).

receipts([1-7, 3-21, 8-46]).

question("What do 3 cost, at 7 each, with 10 off from 5?", price(rule(7, 5, 10), 3, P),
         bag(P, [21])).
question("What do 5 cost, at 7 each, with 10 off from 5?", price(rule(7, 5, 10), 5, P),
         bag(P, [25])).
question("How many cost 46, at 7 each, with 10 off from 5?", price(rule(7, 5, 10), N, 46),
         set(N, [8])).
question("Does 10 off from 6 explain the receipts?", ( receipts(Rs), explains(rule(7, 6, 10), Rs) ),
         yes).
question("Which rules explain the receipts?", ( receipts(Rs), explains(R, Rs) ),
         bag(R, [rule(7, 4, 10), rule(7, 5, 10), rule(7, 6, 10), rule(7, 7, 10), rule(7, 8, 10)])).
question("Which orders would tell you more?", ( receipts(Rs), next_order(Rs, N) ),
         set(N, [4, 5, 6, 7])).
question("Which would still help if 5 cost 35?", ( receipts(Rs), next_order([5-35|Rs], N) ),
         set(N, [6, 7])).
question("Is there a rule if 1 costs 7 and 2 cost 20?", explains(_, [1-7, 2-20]), no).
question("Does any order help when there's only one rule left?", next_order([1-7, 5-35, 6-32], _),
         no).
