:- use_module(exercise(03/05)).

million(List) :- numlist(1, 1000000, List).

question("How many items are in [a, b, c]?", size([a, b, c], N), set(N, [3])).
question("Is [a, b] of size 3?", size([a, b], 3), no).
question("What is the total of 3, 4 and 5?", total([3, 4, 5], Sum), set(Sum, [12])).
question("What is the total of nothing?", total([], Sum), set(Sum, [0])).
question("Is [a, b] longer than [c]?", longer([a, b], [c]), yes).
question("Is [a] longer than [c]?", longer([a], [c]), no).
question("Which lists are longer than [a]?", longer(List, [a]), list(List, [[_, _|_]])).
question("Which lists are shorter than [a, b]?", longer([a, b], List), list(List, [[], [_]])).
question("Which lists have 3 items? It should refuse.", size(_, 3), error(error(_, _))).
question("What do you get if the end isn't known? It should refuse.", size([a, b|_], _),
         error(error(_, _))).
question("Which lists have the total 6? It should refuse.", total(_, 6), error(error(_, _))).
question("How many items are in a list of a million?", ( million(List), size(List, N) ),
         first(N, 1000000)).
question("What is the total of 1 to 1,000,000?", ( million(List), total(List, Sum) ),
         first(Sum, 500000500000)).
