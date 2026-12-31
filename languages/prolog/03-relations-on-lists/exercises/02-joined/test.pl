:- use_module(exercise(03/02)).

question("What is [a, b] joined with [c]?", joined([a, b], [c], Zs), set(Zs, [[a, b, c]])).
question("What is [] joined with [c]?", joined([], [c], Zs), set(Zs, [[c]])).
question("What comes before [c] in [a, b, c]?", joined(Xs, [c], [a, b, c]), set(Xs, [[a, b]])).
question("What comes after [a] in [a, b, c]?", joined([a], Ys, [a, b, c]), set(Ys, [[b, c]])).
question("In which ways can you split [a, b]?", joined(Xs, Ys, [a, b]),
         list(Xs-Ys, [[]-[a, b], [a]-[b], [a, b]-[]])).
question("Does [a, b] end with [a]?", joined(_, [a], [a, b]), no).
