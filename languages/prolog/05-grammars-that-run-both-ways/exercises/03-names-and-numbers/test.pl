:- use_module(exercise(05/03)).

question("Which number is 120?", phrase(number(N), `120`), set(N, [120])).
question("Is 12a a number?", phrase(number(_), `12a`), no).
question("Is nothing a number?", phrase(number(_), ``), no).
question("Which name is width?", phrase(name(N), `width`), set(N, [width])).
question("What does width=120 mean?", phrase(setting(S), `width=120`), set(S, [width = 120])).
question("Is width= a setting?", phrase(setting(_), `width=`), no).
question("Is my width=3 a setting?", phrase(setting(_), `my width=3`), no).
question("Is width=wide a setting?", phrase(setting(_), `width=wide`), no).
question("What does width2=120 mean?", phrase(setting(S), `width2=120`), set(S, [width2 = 120])).
question("Is 2width=3 a setting?", phrase(setting(_), `2width=3`), no).
