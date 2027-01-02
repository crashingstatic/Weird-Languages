:- use_module(exercise(08/09)).

% 1. Brackets. The fast version counts them.
nested(List) :- phrase(nested, List), !.

nested --> [].
nested --> [open], nested, [close], nested.

counted(List) :-
    findall(o, member(open, List), Os), findall(c, member(close, List), Cs), same_length(Os, Cs).

% The next try also looks at the first and the last one.
counted_better([]).
counted_better(List) :- counted(List), List = [open|_], append(_, [close], List).

% This one is right. It keeps the number of open brackets, which must not go below zero.
counted_right(List) :- depth(List, 0).

depth([], 0).
depth([open|List], N0) :- N is N0 + 1, depth(List, N).
depth([close|List], N0) :- N0 > 0, N is N0 - 1, depth(List, N).

% 2. Is an item in there twice? The fast version only looks at neighbors.
twice(List) :- append(_, [X|Rest], List), member(X, Rest), !.

twice_nearby(List) :- append(_, [X, X|_], List), !.

% 3. The same from both ends? The fast version stops after two items.
mirrored(List) :- reverse(List, List).

mirrored_ends(List) :- reverse(List, Back), ( List = [A, B|_] -> Back = [A, B|_] ; true ).

question("Is there a counterexample if both are the same?",
         counterexample(5, [a, b], twice, twice, _), no).
question("Where does counting brackets go wrong first?",
         counterexample(6, [open, close], counted, nested, L), first(L, [close, open])).
question("Is a list of 1 item too short to show it?",
         counterexample(1, [open, close], counted, nested, _), no).
question("And if the first and the last one are right?",
         counterexample(6, [open, close], counted_better, nested, L),
         first(L, [open, close, close, open, open, close])).
question("How long is the shortest list where looking at neighbors fails?",
         ( counterexample(5, [a, b, c], twice_nearby, twice, L), length(L, N) ), first(N, 3)).
question("How long for a mirror that only checks two items?",
         ( counterexample(6, [a, b], mirrored_ends, mirrored, L), length(L, N) ), first(N, 6)).
question("Is there any up to 8 for the right one?",
         counterexample(8, [open, close], counted_right, nested, _), no).
