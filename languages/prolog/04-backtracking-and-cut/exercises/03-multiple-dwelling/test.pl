:- use_module(exercise(04/03)).

question("Where does everyone live?", dwelling(B, C, F, M, S),
         bag([B, C, F, M, S], [[3, 2, 4, 5, 1]])).
question("Can Smith live on floor 5?", dwelling(_, _, _, _, 5), no).
question("Who lives where, if Baker is on floor 3?", dwelling(3, C, F, M, S),
         bag([C, F, M, S], [[2, 4, 5, 1]])).
