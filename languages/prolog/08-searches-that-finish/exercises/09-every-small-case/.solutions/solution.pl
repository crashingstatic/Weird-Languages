:- module(a08_every_small_case, [counterexample/5]).
:- use_module(exercise(04/08)).

:- meta_predicate counterexample(+, +, 1, 1, -), disagree(1, 1, +).

% counterexample(+Max, +Items, :Fast, :Slow, -List)
counterexample(Max, Items, Fast, Slow, List) :-
    shortest(Max, List, ( all_from(List, Items), disagree(Fast, Slow, List) )).

% all_from(?List, +Items): each item of List is one of Items.
all_from([], _).
all_from([X|Xs], Items) :- member(X, Items), all_from(Xs, Items).

disagree(Fast, Slow, List) :- call(Fast, List), \+ call(Slow, List).
disagree(Fast, Slow, List) :- \+ call(Fast, List), call(Slow, List).
