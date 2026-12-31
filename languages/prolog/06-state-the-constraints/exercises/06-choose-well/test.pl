:- use_module(exercise(06/06)).

attacks(Queens) :-
    nth1(C1, Queens, R1), nth1(C2, Queens, R2), C1 < C2, ( R1 =:= R2 ; abs(R1 - R2) =:= C2 - C1 ).

question("How can you place 4 queens?", queens(4, Qs), bag(Qs, [[2, 4, 1, 3], [3, 1, 4, 2]])).
question("Can you place 3 queens?", queens(3, _), no).
question("How many ways are there for 6 queens?",
         ( findall(Qs, queens(6, Qs), All), length(All, N) ), first(N, 4)).
question("Where are the others, if the first of 5 queens is in row 3?", queens(5, [3|Qs]),
         set(Qs, [[1, 4, 2, 5], [5, 2, 4, 1]])).
question("Can you place 24 queens?", ( once(queens(24, Qs)), length(Qs, 24), \+ attacks(Qs) ),
         work(6000000, yes)).
