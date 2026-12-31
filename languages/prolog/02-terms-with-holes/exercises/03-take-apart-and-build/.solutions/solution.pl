:- module(a02_take_apart_and_build, [ends/3, vertical/1, reversed/2]).

% These say what the shapes look like. Taking apart and building are the same thing here.
ends(line(Start, End), Start, End).

vertical(line(point(X, _), point(X, _))).

reversed(line(A, B), line(B, A)).
