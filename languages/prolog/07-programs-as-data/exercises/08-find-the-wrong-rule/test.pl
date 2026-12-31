:- use_module(exercise(07/08)).
:- use_module(programs, []).

% What's right? These know, and they don't look at the program.
right(Goal) :- nb_getval(asked, N0), N is N0 + 1, nb_setval(asked, N), true_answer(Goal).

true_answer(sorted(Xs, Ys)) :- msort(Xs, Ys).
true_answer(insert(X, Xs, Ys)) :- msort([X|Xs], Ys).
true_answer(price(Item, Price)) :- member(Item-Price, [chair-60, desk-90, lamp-40, rug-30]).
true_answer(sum(Items, Sum)) :-
    findall(P, ( member(I, Items), true_answer(price(I, P)) ), Ps), sum_list(Ps, Sum).
true_answer(bill(Items, Total)) :-
    true_answer(sum(Items, Sum)), true_answer(discounted(Sum, Total)).
true_answer(discounted(Sum, Total)) :- ( Sum >= 100 -> Total =:= Sum - 10 ; Total =:= Sum ).
true_answer(X is Y) :- X =:= Y.
true_answer(X < Y) :- X < Y.
true_answer(X > Y) :- X > Y.
true_answer(X =< Y) :- X =< Y.
true_answer(X >= Y) :- X >= Y.

find(Goal, Step) :- nb_setval(asked, 0), once(culprit(programs, Goal, right, Step)).

question("Which step makes insert(3, [1, 2], _) wrong?", find(insert(3, [1, 2], _), Step),
         bag(Step, [insert(3, [1, 2], [1, 3, 2])-[3 > 1]])).
question("Which step makes the order of 3, 1, 2 wrong?", find(sorted([3, 1, 2], _), Step),
         bag(Step, [insert(3, [1, 2], [1, 3, 2])-[3 > 1]])).
question("Which step makes the order of 1, 4, 2, 3 wrong?", find(sorted([1, 4, 2, 3], _), Step),
         bag(Step, [insert(4, [2, 3], [2, 4, 3])-[4 > 2]])).
question("What's wrong with the bill for a desk and a lamp?", find(bill([desk, lamp], _), Step),
         bag(Step, [price(lamp, 4)-[]])).
question("Does it take at most 20 questions for ten items?",
         ( find(sorted([1, 2, 3, 4, 5, 6, 7, 10, 8, 9], _), Step), nb_getval(asked, N), N =< 20 ),
         bag(Step, [insert(10, [8, 9], [8, 10, 9])-[10 > 8]])).
