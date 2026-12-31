:- module(a08_every_small_case, [counterexample/5]).
:- use_module(exercise(04/08)).

:- meta_predicate counterexample(+, +, 1, 1, -).

% The old way: a handful of good examples
counterexample(Max, Items, Fast, Slow, List) :-
    Items = [A|_], append(_, [B], Items),
    member(List, [[], [A], [B], [A, A], [A, B], [A, A, B, B], [A, B, A, B]]),
    length(List, N), N =< Max,
    ( call(Fast, List) -> \+ call(Slow, List) ; call(Slow, List) ).
