:- module(a01_shared_birthdays, [share_birthday/2, needs_two_cakes/1]).

born(ann, may_1).
born(bob, may_1).
born(cat, june_2).
born(dan, july_4).
born(eva, june_2).

% share_birthday(?A, ?B): two different people were born on the same day.
share_birthday(_A, _B) :- ___.

% needs_two_cakes(?Day): at least two people were born on Day.
needs_two_cakes(_Day) :- ___.
