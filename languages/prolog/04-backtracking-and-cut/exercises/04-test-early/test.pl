:- use_module(exercise(04/04)).

question("What is [3, 1, 2], sorted?", sorted([3, 1, 2], L), set(L, [[1, 2, 3]])).
question("What is [2, 1, 2], sorted?", sorted([2, 1, 2], L), set(L, [[1, 2, 2]])).
question("Is [2, 1] sorted?", sorted([1, 2], [2, 1]), no).
question("Can you sort 12 numbers?", sorted([7, 3, 12, 1, 9, 5, 11, 2, 10, 4, 8, 6], L),
         work(500000, first(L, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]))).
question("How can three guests sit?", seated([bob, cat, ann], Row),
         set(Row, [[ann, bob, cat], [cat, bob, ann]])).
question("Can Ann, Dan and Gus sit in a row?", seated([ann, dan, gus], _), no).
question("How can 12 guests sit?",
         seated([gus, cat, leo, ann, hal, dan, joe, bob, kim, eva, ida, fay], Row),
         work(500000, first(Row, [leo, kim, joe, ida, hal, gus, fay, eva, dan, cat, bob, ann]))).
