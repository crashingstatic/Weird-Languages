:- module(a04_multiple_dwelling, [breaks/2, dwelling/5, only_breaks/2]).

% A home is home(Baker, Cooper, Fletcher, Miller, Smith): the floor that each lives on.

% home(?Home): five people on five different floors.
home(home(B, C, F, M, S)) :- permutation([1, 2, 3, 4, 5], [B, C, F, M, S]).

% Each rule of the puzzle has a number that you can ask for. In Haskell it was a line of code, which
% could only say yes or no.

% breaks(+Home, ?Rule): Home breaks the rule with this number.
breaks(home(5, _, _, _, _), 1).
breaks(home(_, 1, _, _, _), 2).
breaks(home(_, _, 5, _, _), 3).
breaks(home(_, _, 1, _, _), 3).
breaks(home(_, C, _, M, _), 4) :- M < C.
breaks(home(_, _, F, _, S), 5) :- next_to(F, S).
breaks(home(_, C, F, _, _), 6) :- next_to(F, C).

next_to(Floor1, Floor2) :- abs(Floor1 - Floor2) =:= 1.

% `home` goes first in both, because \+ can't fill a hole.

% dwelling(?Baker, ?Cooper, ?Fletcher, ?Miller, ?Smith): nothing is wrong with these floors.
dwelling(Baker, Cooper, Fletcher, Miller, Smith) :-
    Home = home(Baker, Cooper, Fletcher, Miller, Smith),
    home(Home),
    \+ breaks(Home, _).

% only_breaks(?Home, ?Rule): Home breaks Rule, and no other. Ask for the Rule alone, and you get the
% ones that the puzzle needs: without it, there'd be another solution. Here that's all six.
only_breaks(Home, Rule) :-
    home(Home),
    breaks(Home, Rule),
    \+ ( breaks(Home, Other), dif(Other, Rule) ).
