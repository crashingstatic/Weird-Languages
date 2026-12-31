:- use_module(exercise(03/01)).

question("Is b in [a, b, c]?", in_list(b, [a, b, c]), yes).
question("Is d in [a, b, c]?", in_list(d, [a, b, c]), no).
question("Is anything in the empty list?", in_list(_, []), no).
question("What's in [a, b, c]?", in_list(X, [a, b, c]), list(X, [a, b, c])).
question("Which lists have x in them? (the first three)", in_list(x, List),
         take(3, List, [[x|_], [_, x|_], [_, _, x|_]])).
question("What's second in [a, b, c]?", second(X, [a, b, c]), set(X, [b])).
question("Is anything second in [a]?", second(_, [a]), no).
