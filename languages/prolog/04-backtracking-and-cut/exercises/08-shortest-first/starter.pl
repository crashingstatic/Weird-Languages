:- module(a04_shortest_first, [shortest/2, shortest/3, move/3, measure/2]).

:- meta_predicate shortest(?, 0), shortest(+, ?, 0).

% shortest(?List, :Goal): Goal is true, with the shortest List first
shortest(_List, _Goal) :- ___.

% shortest(+Max, ?List, :Goal): the same, for lists of at most Max items
shortest(_Max, _List, _Goal) :- ___.

% The jugs hold 3 and 5 gallons. A state is jugs(Small, Big).

% TASK: write move(Jugs0, Move, Jugs) and measure(Gallons, Moves).
