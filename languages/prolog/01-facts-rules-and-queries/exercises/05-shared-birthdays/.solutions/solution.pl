:- module(a01_shared_birthdays, [share_birthday/2, needs_two_cakes/1]).

born(ann, may_1).
born(bob, may_1).
born(cat, june_2).
born(dan, july_4).
born(eva, june_2).

% `dif` could go first, last or in the middle. It's a statement, not a step.

% share_birthday(?A, ?B): two different people were born on the same day.
share_birthday(A, B) :- dif(A, B), born(A, Day), born(B, Day).

% needs_two_cakes(?Day): at least two people were born on Day.
needs_two_cakes(Day) :- share_birthday(A, _), born(A, Day).
