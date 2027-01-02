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

% Both have the same shape: take an item, test it against the one before, and go on with the rest.

% sorted(+List, ?Sorted)
sorted([], []).
sorted(List, [X|Sorted]) :- select(X, List, Rest), sorted_after(X, Rest, Sorted).

sorted_after(_, [], []).
sorted_after(X, List, [Y|Sorted]) :- select(Y, List, Rest), X =< Y, sorted_after(Y, Rest, Sorted).

% seated(+Guests, ?Row)
seated([], []).
seated(Guests, [A|Row]) :- select(A, Guests, Rest), seated_after(A, Rest, Row).

seated_after(_, [], []).
seated_after(A, Guests, [B|Row]) :-
    select(B, Guests, Rest), can_talk(A, B), seated_after(B, Rest, Row).

can_talk(A, B) :- speaks(A, Language), speaks(B, Language).
