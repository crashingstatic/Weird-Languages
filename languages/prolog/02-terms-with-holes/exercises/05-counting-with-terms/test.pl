:- use_module(exercise(02/05)).

question("What is 2 + 1?", added(s(s(z)), s(z), C), set(C, [s(s(s(z)))])).
question("Is 1 + 1 = 3?", added(s(z), s(z), s(s(s(z)))), no).
question("What is 3 - 2?", added(s(s(z)), B, s(s(s(z)))), set(B, [s(z)])).
question("What must you add 1 to, to get 3?", added(A, s(z), s(s(s(z)))), set(A, [s(s(z))])).
question("In which ways can you split 3?", added(A, B, s(s(s(z)))),
         set(A+B, [z+s(s(s(z))), s(z)+s(s(z)), s(s(z))+s(z), s(s(s(z)))+z])).
question("What is twice 2?", doubled(s(s(z)), B), set(B, [s(s(s(s(z))))])).
question("What is half of 4?", doubled(A, s(s(s(s(z))))), set(A, [s(s(z))])).
question("Is 1 less than 3?", less(s(z), s(s(s(z)))), yes).
question("Is 2 less than 2?", less(s(s(z)), s(s(z))), no).
question("What is less than 2?", less(A, s(s(z))), set(A, [z, s(z)])).
