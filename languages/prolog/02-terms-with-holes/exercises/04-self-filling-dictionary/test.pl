:- use_module(exercise(02/04)).

phone_book(entry(ann, 5551, entry(bob, 5552, _))).

question("What is Bob's number?", ( phone_book(D), look(bob, D, N) ), first(N, 5552)).
question("Can Ann have two numbers?", ( phone_book(D), once(look(ann, D, 5559)) ), no).
question("Ask for Cat first. What do you have once she's added?",
         ( phone_book(D), once(look(cat, D, Early)), once(look(cat, D, 5553)) ),
         first(Early, 5553)).
question("Can you start from nothing, and find both?",
         ( once(look(ann, D, 1)), once(look(bob, D, 2)), once(look(ann, D, A)),
           once(look(bob, D, B)) ),
         first(A-B, 1-2)).
question("What does a dictionary look like after two lookups?",
         ( once(look(ann, D, 1)), once(look(bob, D, _)) ),
         first(D, entry(ann, 1, entry(bob, _, _)))).
