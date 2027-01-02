:- module(a04_multiple_dwelling, [breaks/2, dwelling/5, only_breaks/2]).

% A home is home(Baker, Cooper, Fletcher, Miller, Smith): the floor that each lives on.

% home(?Home): five people on five different floors.
home(home(B, C, F, M, S)) :- permutation([1, 2, 3, 4, 5], [B, C, F, M, S]).

% breaks(+Home, ?Rule): Home breaks the rule with this number. Rule 1 is done.
breaks(home(5, _, _, _, _), 1).
breaks(___, ___).

% dwelling(?Baker, ?Cooper, ?Fletcher, ?Miller, ?Smith): nothing is wrong with these floors.
dwelling(Baker, Cooper, Fletcher, Miller, Smith) :- ___.

% only_breaks(?Home, ?Rule): Home breaks Rule, and no other.
only_breaks(Home, Rule) :- ___.
