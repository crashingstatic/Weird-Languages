:- use_module(exercise(02/01)).

puzzle(1, X, point(X, 4) = point(3, 4)).
puzzle(2, X, line(point(1, 2), X) = line(_, point(5, 6))).
puzzle(3, X, pair(Y, Y) = pair(7, X)).
puzzle(4, X, tree(leaf, X) = tree(leaf, tree(leaf, leaf))).
puzzle(5, X, point(X, X) = point(1, 2)).
puzzle(6, X, f(X, b) = f(g(Y), Y)).

right(Number) :-
    answer(Number, Answer), puzzle(Number, X, Question),
    ( call(Question) -> Answer == X ; Answer == no ).

question("Is your answer to 1 right?", right(1), yes).
question("Is your answer to 2 right?", right(2), yes).
question("Is your answer to 3 right?", right(3), yes).
question("Is your answer to 4 right?", right(4), yes).
question("Is your answer to 5 right?", right(5), yes).
question("Is your answer to 6 right?", right(6), yes).
