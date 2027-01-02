:- use_module(exercise(01/03)).

question("Is Portugal next to Spain?", next_to(portugal, spain), yes).
question("Is Spain next to Portugal?", next_to(spain, portugal), yes).
question("What's next to France?", next_to(france, Y), set(Y, [italy, spain])).
question("Is France next to England?", next_to(france, england), no).
question("Where can you go from France?", connected(france, Y), set(Y, [england, italy, spain])).
question("Where can you go from England?", connected(england, Y), set(Y, [france])).
question("From where can you get to Italy?", connected(X, italy), set(X, [france])).
