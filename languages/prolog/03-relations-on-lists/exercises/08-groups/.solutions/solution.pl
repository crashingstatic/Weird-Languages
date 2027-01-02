:- module(a03_groups, [groups/2]).

groups([], []).
groups([X|Xs], [[X|Same]|Groups]) :-
    run(X, Xs, Same, Rest),
    groups(Rest, Groups).

% run(?X, ?List, ?Same, ?Rest): List starts with Same, which are all X, and Rest starts with
% something else.
run(_, [], [], []).
run(X, [X|Xs], [X|Same], Rest) :- run(X, Xs, Same, Rest).
% `dif` holds the two groups apart, even if nobody knows yet what Y is.
run(X, [Y|Ys], [], [Y|Ys]) :- dif(X, Y).
