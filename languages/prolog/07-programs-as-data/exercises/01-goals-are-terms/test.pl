:- use_module(exercise(07/01)).

is_vowel(X) :- member(X, [a, e, i, o, u]).

question("Can you ask member?", ask(member, [X, [a, b]]), bag(X, [a, b])).
question("Can you ask append backward?", ask(append, [Xs, [c], [a, b, c]]), bag(Xs, [[a, b]])).
question("Is 5 < 3?", ask(<, [5, 3]), no).
question("What is the name of member(X, [a, b])?", name_of(member(_, [a, b]), Name, N),
         bag(Name/N, [member/2])).
question("What is the name of true?", name_of(true, Name, N), bag(Name/N, [true/0])).
question("Which numbers are larger than 3?", kept(<(3), [1, 5, 3, 4], L), bag(L, [[5, 4]])).
question("Which letters are vowels?", kept(is_vowel, [c, e, a, d], L), bag(L, [[e, a]])).
