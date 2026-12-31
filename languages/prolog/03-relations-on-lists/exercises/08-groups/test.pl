:- use_module(exercise(03/08)).

question("What are the groups of a a b a?", groups([a, a, b, a], Groups),
         list(Groups, [[[a, a], [b], [a]]])).
question("What are the groups of the empty list?", groups([], Groups), list(Groups, [[]])).
question("Which list has the groups a a, b and a?", groups(List, [[a, a], [b], [a]]),
         list(List, [[a, a, b, a]])).
question("Can two groups of a be neighbors?", groups(_, [[a], [a]]), no).
question("Can a group have different items?", groups(_, [[a, b]]), no).
question("Can a group be empty?", groups(_, [[a], [], [b]]), no).
question("What must X be, if X and b are two groups?", ( groups([X, b], [[_], [_]]), X = b ), no).
question("Can 10,000 items be grouped quickly?",
         ( numlist(1, 10000, List), groups(List, Groups), length(Groups, N) ),
         work(500000, first(N, 10000))).
