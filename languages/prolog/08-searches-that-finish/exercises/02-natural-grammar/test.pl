:- use_module(exercise(08/02)).

question("How do you read 42?", phrase(expression(E), `42`), bag(E, [42])).
question("How do you read 8-3-2?", phrase(expression(E), `8-3-2`), bag(E, [(8-3)-2])).
question("How do you read 1+2*3?", phrase(expression(E), `1+2*3`), bag(E, [1+(2*3)])).
question("How do you read 2*3*4-5+6?", phrase(expression(E), `2*3*4-5+6`),
         bag(E, [(((2*3)*4)-5)+6])).
question("Is 8- an expression?", phrase(expression(_), `8-`), no).
question("Is there an expression in 1+*2?", phrase(expression(_), `1+*2`), no).
question("How do you read 9-1-1-1-1-1-1-1?", ( phrase(expression(E), `9-1-1-1-1-1-1-1`), X is E ),
         bag(X, [2])).
question("How do you read 2^3^2?", phrase(expression(E), `2^3^2`), bag(E, [2^(3^2)])).
question("How do you read 2*3^2?", phrase(expression(E), `2*3^2`), bag(E, [2*(3^2)])).
question("How do you read 10-2^2^1-3?", phrase(expression(E), `10-2^2^1-3`),
         bag(E, [(10-2^(2^1))-3])).
