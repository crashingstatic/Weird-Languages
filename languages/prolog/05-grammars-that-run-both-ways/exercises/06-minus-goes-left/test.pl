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
question("Which signs between 8, 3 and 2 make 3?",
         ( Text = [0'8, A, 0'3, B, 0'2], phrase(expression(E), Text), 3 =:= E ),
         bag([A, B], [`--`])).
question("Which signs between 9, 4, 2 and 1 make 4?",
         ( Text = [0'9, A, 0'4, B, 0'2, C, 0'1], phrase(expression(E), Text), 4 =:= E ),
         bag([A, B, C], [`--+`])).
