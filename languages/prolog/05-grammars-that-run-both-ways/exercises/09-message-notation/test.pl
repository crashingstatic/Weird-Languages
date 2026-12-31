:- use_module(exercise(05/09)).

question("Which message is Na?", phrase(message(M), `Na`), bag(M, ['Na'])).
question("Which message is A, B, Na?", phrase(message(M), `A, B, Na`),
         bag(M, [pair('A', pair('B', 'Na'))])).
question("Which message is {Na, A}pk(B)?", phrase(message(M), `{Na, A}pk(B)`),
         bag(M, [enc(pair('Na', 'A'), pk('B'))])).
question("Which message is {Nb}Kab?", phrase(message(M), `{Nb}Kab`), bag(M, [enc('Nb', 'Kab')])).
question("Which message is a box in a box?", phrase(message(M), `{{Na, A}pk(B), C}k(A,S)`),
         bag(M, [enc(pair(enc(pair('Na', 'A'), pk('B')), 'C'), k('A', 'S'))])).
question("Which message is two boxes?", phrase(message(M), `A, {Na, B}k(A,S), {Nb}Kab`),
         bag(M, [pair('A', pair(enc(pair('Na', 'B'), k('A', 'S')), enc('Nb', 'Kab')))])).
question("Which message has a pair on the left, and one for a key?",
         phrase(message(M), `(Na, B), {A}(Na, Nb)`),
         bag(M, [pair(pair('Na', 'B'), enc('A', pair('Na', 'Nb')))])).
question("Is an open box a message?", phrase(message(_), `{Na, A`), no).
question("Is a box without a key a message?", phrase(message(_), `{Na, A}`), no).
question("How do you write a box in a box?",
         phrase(message(enc(pair('Kab', enc(pair('Kab', 'A'), k('B', 'S'))), k('A', 'S'))), Text),
         bag(Text, [`{Kab, {Kab, A}k(B,S)}k(A,S)`])).
question("How do you write a pair on the left?", phrase(message(pair(pair('Na', 'Nb'), 'A')), Text),
         bag(Text, [`(Na, Nb), A`])).
question("How do you write a pair on the right?",
         phrase(message(pair('Na', pair('Nb', 'A'))), Text), bag(Text, [`Na, Nb, A`])).
