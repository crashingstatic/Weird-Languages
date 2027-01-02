:- module(programs, []).
% Two programs, each with one mistake

sorted([], []).
sorted([X|Xs], Ys) :- sorted(Xs, Ys0), insert(X, Ys0, Ys).

insert(X, [], [X]).
insert(X, [Y|Ys], [X, Y|Ys]) :- X =< Y.
insert(X, [Y|Ys], [Y, X|Ys]) :- X > Y.

bill(Items, Total) :- sum(Items, Sum), discounted(Sum, Total).

sum([], 0).
sum([Item|Items], Sum) :- price(Item, Price), sum(Items, Sum0), Sum is Sum0 + Price.

discounted(Sum, Total) :- Sum >= 100, Total is Sum - 10.
discounted(Sum, Sum) :- Sum < 100.

price(chair, 60).
price(desk, 90).
price(lamp, 4).
price(rug, 30).
