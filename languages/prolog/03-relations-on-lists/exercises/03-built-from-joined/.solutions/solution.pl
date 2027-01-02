:- module(a03_built_from_joined, [starts_with/2, ends_with/2, last_item/2, neighbors/3]).
:- use_module(exercise(03/02)).

starts_with(List, Start) :- joined(Start, _, List).

ends_with(List, End) :- joined(_, End, List).

last_item(List, X) :- joined(_, [X], List).

% Something, then A and B, then something else. That's the definition and the program.
neighbors(A, B, List) :- joined(_, [A, B|_], List).
