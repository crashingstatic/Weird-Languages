:- use_module(exercise(05/02)).

question("Is the cat sleep a sentence?", phrase(sentence, [the, cat, sleep]), yes).
question("Is the cat and the dog and the cat sleep a sentence?",
         phrase(sentence, [the, cat, and, the, dog, and, the, cat, sleep]), yes).
question("Is the cat and sleep a sentence?", phrase(sentence, [the, cat, and, sleep]), no).
question("What's left after the animals in the dog sleep now?",
         animals([the, dog, sleep, now], Rest), set(Rest, [[sleep, now]])).
question("What can be left after the animals in the cat and the dog?",
         animals([the, cat, and, the, dog], Rest), set(Rest, [[], [and, the, dog]])).
question("What are the first three sentences?", phrase(sentence, Words),
         take(3, Words, [[the, cat, sleep], [the, dog, sleep], [the, cat, and, the, cat, sleep]])).
