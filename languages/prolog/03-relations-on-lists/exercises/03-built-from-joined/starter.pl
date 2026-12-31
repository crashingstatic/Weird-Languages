:- module(a03_built_from_joined, [starts_with/2, ends_with/2, last_item/2, neighbors/3]).
:- use_module(exercise(03/02)).

% TASK: fill each blank with one use of joined/3.

starts_with(List, Start) :- joined(Start, _, List).

ends_with(List, End) :- ___.

last_item(List, X) :- ___.

% B comes right after A, somewhere in List.
neighbors(A, B, List) :- ___.
