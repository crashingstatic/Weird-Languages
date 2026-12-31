:- use_module(exercise(05/06)).

question("What is 7?", phrase(expression(E), `7`), bag(E, [7])).
question("What is 8-3?", phrase(expression(E), `8-3`), bag(E, [8-3])).
question("What is 8-3-2?", phrase(expression(E), `8-3-2`), bag(E, [(8-3)-2])).
question("What is the value of 10-2+3?", ( phrase(expression(E), `10-2+3`), X is E ), bag(X, [11])).
question("What is 2*3-4*5?", phrase(expression(E), `2*3-4*5`), bag(E, [(2*3)-(4*5)])).
question("What is the value of 20-2*3*2-1?", ( phrase(expression(E), `20-2*3*2-1`), X is E ),
         bag(X, [7])).
question("Is 8- an expression?", phrase(expression(_), `8-`), no).
question("Is nothing an expression?", phrase(expression(_), ``), no).
question("Can you read a sum of 40 numbers?",
         ( numlist(1, 40, Ns), atomic_list_concat(Ns, +, Text), atom_codes(Text, Codes),
           phrase(expression(E), Codes), X is E ),
         bag(X, [820])).
