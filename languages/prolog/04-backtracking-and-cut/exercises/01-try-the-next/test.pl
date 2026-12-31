:- use_module(exercise(04/01)).

question("Which triples are there up to 5?", triple(5, A, B, C), bag(A+B+C, [3+4+5])).
question("Which triples are there up to 20?", triple(20, A, B, C),
         bag(A+B+C, [3+4+5, 5+12+13, 6+8+10, 8+15+17, 9+12+15, 12+16+20])).
question("Is 3, 4, 6 a triple?", triple(10, 3, 4, 6), no).
question("Which triple starts with 7?", triple(30, 7, B, C), bag(B+C, [24+25])).
