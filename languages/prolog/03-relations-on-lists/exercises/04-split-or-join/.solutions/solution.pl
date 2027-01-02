:- module(a03_split_or_join, [fields/3]).
:- use_module(exercise(03/02)).

% The parts say how the list is put together. Nothing here is "splitting" or "joining".

% fields(?Parts, +Separator, ?List)
fields([Part], Separator, Part) :- without(Separator, Part).
fields([Part, Next|Parts], Separator, List) :-
    joined(Part, [Separator|Rest], List),
    without(Separator, Part),
    fields([Next|Parts], Separator, Rest).

% without(+Separator, ?Part): no item of Part is the separator
without(_, []).
without(Separator, [X|Xs]) :- dif(X, Separator), without(Separator, Xs).
