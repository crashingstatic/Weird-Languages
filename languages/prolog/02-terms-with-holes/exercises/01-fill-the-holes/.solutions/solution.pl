:- module(a02_fill_the_holes, [answer/2]).

answer(1, 3).

% A hole can become a whole structure, and not only a number.
answer(2, point(5, 6)).

% Y becomes 7 first. By the time we reach X, both Ys are 7.
answer(3, 7).

% First X and Y are only known to be the same. Two holes have become one, so 3 fills both.
answer(4, 3).

% X would have to be 1 and 2 at once.
answer(5, no).

% X becomes g(Y) while Y is still a hole. Then Y becomes b, and that fills it inside X too.
answer(6, g(b)).
