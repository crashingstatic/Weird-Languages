:- use_module(exercise(02/02)).

question("What is the area of 3 by 4?", area(3, 4, A), first(A, 12)).
question("What is the formula for 3 by 4?", formula(3, 4, F), first(F, 3*4)).
question("Which width and height does 6*7 come from?", formula(W, H, 6*7), first(W-H, 6-7)).
question("What is 2*3 + 4?", value(2*3 + 4, N), first(N, 10)).
question("Are 2*3 and 5+1 the same number?", same_value(2*3, 5+1), yes).
question("Are 2*3 and 3+2 the same number?", same_value(2*3, 3+2), no).
