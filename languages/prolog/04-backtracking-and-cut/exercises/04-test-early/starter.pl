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

% These are correct, and too slow. Make them test early.

% sorted(+List, ?Sorted)
sorted(List, Sorted) :- permutation(List, Sorted), in_order(Sorted).

in_order([]).
in_order([_]).
in_order([X, Y|Rest]) :- X =< Y, in_order([Y|Rest]).

% seated(+Guests, ?Row)
seated(Guests, Row) :- permutation(Guests, Row), all_can_talk(Row).

all_can_talk([]).
all_can_talk([_]).
all_can_talk([A, B|Rest]) :- can_talk(A, B), all_can_talk([B|Rest]).

can_talk(A, B) :- speaks(A, Language), speaks(B, Language).
