:- use_module(exercise(08/05)).

question("Who wins with 4 stones?", outcome(stones, 4, O), bag(O, [lost])).
question("From which piles up to 10 do you win?", ( between(0, 10, N), outcome(stones, N, won) ),
         bag(N, [1, 2, 3, 5, 6, 7, 9, 10])).
question("Do you win with 41 stones?", win(stones, 41), yes).
question("What if you can't move at all?", outcome(garden, d, O), bag(O, [lost])).
question("What's the outcome at a?", outcome(garden, a, O), bag(O, [draw])).
question("How does every place in the garden end?",
         ( member(X, [a, b, c, d, e, f]), outcome(garden, X, O) ),
         bag(X-O, [a-draw, b-draw, c-won, d-lost, e-won, f-lost])).
