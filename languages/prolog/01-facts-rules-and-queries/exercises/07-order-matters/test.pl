:- use_module(exercise(01/07)).

question("Is Dan an ancestor of Zoe?", ancestor(dan, zoe), yes).
question("Is the coin inside the car?", inside(coin, car), yes).
question("Is Zoe an ancestor of Dan?", ancestor(zoe, dan), no).
question("Who are Zoe's ancestors, nearest first?", ancestor(A, zoe),
         list(A, [ann, cat, dan, eve])).
question("Who are Dan's descendants?", ancestor(dan, D), set(D, [ann, bob, cat, zoe])).
question("What is the coin inside, smallest box first?", inside(coin, Box),
         list(Box, [purse, bag, car])).
question("What is inside the bag?", inside(Thing, bag), set(Thing, [coin, key, purse])).
question("Is the car inside anything?", inside(car, _), no).
