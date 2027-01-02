:- module(a03_split_or_join, [fields/3]).
:- use_module(exercise(03/02)).

% The old way: a loop over the items, with an accumulator for the current part.
fields(Parts, Separator, List) :- split(List, Separator, [], Parts).

split([], _, Current, [Part]) :- reverse(Current, Part).
split([X|Xs], Separator, Current, Parts) :-
    (   X == Separator ->
        reverse(Current, Part), Parts = [Part|More], split(Xs, Separator, [], More)
    ;   split(Xs, Separator, [X|Current], Parts) ).
