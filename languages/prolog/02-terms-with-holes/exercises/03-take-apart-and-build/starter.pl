:- module(a02_take_apart_and_build, [ends/3, vertical/1, reversed/2]).

% A line is line(point(X1, Y1), point(X2, Y2)).

% TASK: replace the blank with a line from Start to End.
ends(___, Start, End).

% TASK: replace the blank with the second point. Use _ for a part that can be anything.
vertical(line(point(X, _), ___)).

% TASK: replace the blank.
reversed(line(A, B), ___).
