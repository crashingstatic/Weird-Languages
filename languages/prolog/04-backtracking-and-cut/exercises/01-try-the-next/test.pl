:- use_module(exercise(04/01)).

question("Which six triples come first?", triple(A, B, C),
         take(6, A+B+C, [3+4+5, 6+8+10, 5+12+13, 9+12+15, 8+15+17, 12+16+20])).
question("Is 3, 4, 6 a triple?", triple(3, 4, 6), no).
question("Is 4, 3, 5 a triple?", triple(4, 3, 5), no).
question("Which triples end with 25?", triple(A, B, 25), bag(A+B, [7+24, 15+20])).
question("Which triple starts with 7?", triple(7, B, C), first(B+C, 24+25)).
