:- use_module(exercise(06/04)).

question("How do you encode a a b c c c?", encoded([a, a, b, c, c, c], R),
         bag(R, [[a*2, b*1, c*3]])).
question("How do you encode the empty list?", encoded([], R), bag(R, [[]])).
question("What is a*2, b*1, a*1?", encoded(L, [a*2, b*1, a*1]), bag(L, [[a, a, b, a]])).
question("Can two runs of a be neighbors?", encoded(_, [a*1, a*1]), no).
question("Is there a run with no items?", encoded(_, [a*0]), no).
question("How often does a come up, if the list has 5 items?",
         ( length(L, 5), encoded(L, [a*N, b*3]) ), bag(N, [2])).
question("Can you decode 1,000 times a?", ( encoded(L, [a*1000]), length(L, N) ), bag(N, [1000])).
