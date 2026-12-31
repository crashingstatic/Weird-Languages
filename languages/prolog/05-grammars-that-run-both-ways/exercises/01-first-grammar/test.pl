:- use_module(exercise(05/01)).

question("What does hello bob mean?", phrase(greeting(M), [hello, bob]), set(M, [hi(bob)])).
question("What does good evening all of you mean?",
         phrase(greeting(M), [good, evening, all, of, you]), set(M, [good(evening, everyone)])).
question("Is good ann a greeting?", phrase(greeting(_), [good, ann]), no).
question("How do you say good(morning, everyone)?",
         phrase(greeting(good(morning, everyone)), Words),
         set(Words, [[good, morning, all, of, you]])).
question("Whom can you tell good evening?", phrase(greeting(good(evening, Who)), _),
         set(Who, [ann, bob, everyone])).
question("How many greetings are there?",
         ( findall(Ws, phrase(greeting(_), Ws), All), length(All, N) ), first(N, 9)).
