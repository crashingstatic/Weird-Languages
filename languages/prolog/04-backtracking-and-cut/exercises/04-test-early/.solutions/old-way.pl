:- module(a04_test_early, [sorted/2, seated/2]).

% speaks(Guest, Language)
speaks(ann, english).    speaks(ann, french).
speaks(bob, french).     speaks(bob, german).
speaks(cat, german).     speaks(cat, polish).
speaks(dan, polish).     speaks(dan, czech).
speaks(eva, czech).      speaks(eva, spanish).
speaks(fay, spanish).    speaks(fay, thai).
speaks(gus, thai).       speaks(gus, hindi).
speaks(hal, hindi).      speaks(hal, korean).
speaks(ida, korean).     speaks(ida, dutch).
speaks(joe, dutch).      speaks(joe, greek).
speaks(kim, greek).      speaks(kim, latin).
speaks(leo, latin).

% The old way: insertion sort. It's fast, and it has nothing to say about guests.
sorted([], []).
sorted([X|Xs], Sorted) :- sorted(Xs, Sorted0), insert(X, Sorted0, Sorted).

insert(X, [], [X]).
insert(X, [Y|Ys], [X, Y|Ys]) :- X =< Y.
insert(X, [Y|Ys], [Y|Zs]) :- X > Y, insert(X, Ys, Zs).

seated(Guests, Row) :- permutation(Guests, Row), all_can_talk(Row).

all_can_talk([]).
all_can_talk([_]).
all_can_talk([A, B|Rest]) :- can_talk(A, B), all_can_talk([B|Rest]).

can_talk(A, B) :- speaks(A, Language), speaks(B, Language).
