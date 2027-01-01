:- module(a02_take_apart_and_build, [ends/3, vertical/1, reversed/2]).

% A line is line(point(X1, Y1), point(X2, Y2)).

% ends(?Line, ?Start, ?End): the line runs from Start to End.
ends(___, Start, End).

% vertical(?Line)
vertical(___).

% reversed(?Line1, ?Line2): the same line, drawn from the other end.
reversed(___, ___).
