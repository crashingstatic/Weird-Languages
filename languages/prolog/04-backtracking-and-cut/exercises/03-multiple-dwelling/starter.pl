:- module(a04_multiple_dwelling, [dwelling/5]).

dwelling(Baker, Cooper, Fletcher, Miller, Smith) :-
    permutation([1, 2, 3, 4, 5], [Baker, Cooper, Fletcher, Miller, Smith]),
    Baker =\= 5,
    % TASK: one line for each of the other rules. Fletcher's first rule needs two.
    ___.

% apart(+Floor1, +Floor2): the two floors aren't next to each other.
apart(Floor1, Floor2) :- ___.
