:- use_module(exercise(04/06)).

% ends(Goal): Goal has an answer, and leaves nothing to try after it.
ends(Goal) :- call_cleanup(Goal, Done = yes), ( Done == yes -> true ; !, fail ).

question("What grade is 95?", grade(95, G), set(G, [high])).
question("What grade is 90, and what is 50?", ( grade(90, A), grade(50, B) ), set(A-B, [high-mid])).
question("What grade is 20?", grade(20, G), set(G, [low])).
question("Is 95 also low?", grade(95, low), no).
question("Is 95 also mid?", grade(95, mid), no).
question("Does it end after the grade of 95?", ends(grade(95, _)), yes).
question("Does it end after the grade of 60?", ends(grade(60, _)), yes).
question("What are [1, 4] and [2, 3, 5], merged?", merged([1, 4], [2, 3, 5], L),
         set(L, [[1, 2, 3, 4, 5]])).
question("What are [1, 2] and [1], merged?", merged([1, 2], [1], L), set(L, [[1, 1, 2]])).
question("What is [1] merged with nothing?", merged([1], [], L), set(L, [[1]])).
question("Is [2, 1] a way to merge [1] and [2]?", merged([1], [2], [2, 1]), no).
question("Does it end after merging?", ends(merged([1, 4, 4], [2, 4, 5], _)), yes).
