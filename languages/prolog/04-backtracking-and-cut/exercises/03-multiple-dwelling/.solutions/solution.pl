:- module(a04_multiple_dwelling, [dwelling/5]).

dwelling(Baker, Cooper, Fletcher, Miller, Smith) :-
    permutation([1, 2, 3, 4, 5], [Baker, Cooper, Fletcher, Miller, Smith]),
    Baker =\= 5,
    Cooper =\= 1,
    Fletcher =\= 5,
    Fletcher =\= 1,
    Miller > Cooper,
    apart(Smith, Fletcher),
    apart(Fletcher, Cooper).

% apart(+Floor1, +Floor2): the two floors aren't next to each other.
apart(Floor1, Floor2) :- abs(Floor1 - Floor2) =\= 1.
