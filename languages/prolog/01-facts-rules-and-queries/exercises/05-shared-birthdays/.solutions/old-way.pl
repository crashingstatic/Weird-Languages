:- module(a01_shared_birthdays, [share_birthday/2, needs_two_cakes/1]).

born(ann, may_1).
born(bob, may_1).
born(cat, june_2).
born(dan, july_4).
born(eva, june_2).

% The old way: check the special case first, then do the work.
% `\=` asks whether A and B can't be equal at this moment. Two holes always can.
share_birthday(A, B) :- A \= B, born(A, Day), born(B, Day).

needs_two_cakes(Day) :- share_birthday(A, _), born(A, Day).
