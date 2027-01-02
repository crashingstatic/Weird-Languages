:- use_module(exercise(04/03)).

question("Where does everyone live?", dwelling(B, C, F, M, S),
         bag([B, C, F, M, S], [[3, 2, 4, 5, 1]])).
question("Can Smith live on floor 5?", dwelling(_, _, _, _, 5), no).
question("Who lives where, if Baker is on floor 3?", dwelling(3, C, F, M, S),
         bag([C, F, M, S], [[2, 4, 5, 1]])).
question("What's wrong with 5, 4, 3, 2, 1?", breaks(home(5, 4, 3, 2, 1), Rule),
         set(Rule, [1, 4, 6])).
question("What's wrong with 2, 1, 5, 3, 4?", breaks(home(2, 1, 5, 3, 4), Rule),
         set(Rule, [2, 3, 5])).
question("Who could live where, if only rule 1 didn't count?", only_breaks(Home, 1),
         set(Home, [home(5, 2, 4, 3, 1)])).
question("Which rules does the puzzle need?", only_breaks(_, Rule), set(Rule, [1, 2, 3, 4, 5, 6])).
