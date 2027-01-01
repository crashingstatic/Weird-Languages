:- use_module(exercise(07/01)).

parent(eve, dan).
parent(dan, cat).
parent(cat, ann).
parent(cat, bob).

question("Can you ask member?", ask(member, [X, [a, b]]), bag(X, [a, b])).
question("Can you ask append backward?", ask(append, [Xs, [c], [a, b, c]]), bag(Xs, [[a, b]])).
question("Is 5 < 3?", ask(<, [5, 3]), no).
question("What is the name of member(X, [a, b])?", name_of(member(_, [a, b]), Name, N),
         bag(Name/N, [member/2])).
question("What is the name of true?", name_of(true, Name, N), bag(Name/N, [true/0])).
question("What is [1, 2, 3], with 10 added to each?", mapped(plus(10), [1, 2, 3], L),
         bag(L, [[11, 12, 13]])).
question("Which list gives [11, 12] if you add 10 to each?", mapped(plus(10), L, [11, 12]),
         bag(L, [[1, 2]])).
question("Who are the children of Eve and Cat?", mapped(parent, [eve, cat], L),
         bag(L, [[dan, ann], [dan, bob]])).
question("Whose children are Cat and Ann?", mapped(parent, L, [cat, ann]), bag(L, [[dan, cat]])).
question("What was added to each, to get from [1, 2] to [4, 5]?", mapped(plus(N), [1, 2], [4, 5]),
         bag(N, [3])).
