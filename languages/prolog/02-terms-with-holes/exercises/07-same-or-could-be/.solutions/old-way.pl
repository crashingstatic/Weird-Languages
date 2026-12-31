:- module(a02_same_or_could_be, [same_description/2, could_be/2, ruled_out/2, other_bag/2]).

% The old way: `=` compares two things, and `\=` is its opposite.
same_description(A, B) :- A == B.

could_be(Description, Bag) :- Description = Bag.

ruled_out(Description, Bag) :- Description \= Bag.

other_bag(Description, Bag) :- Description \== Bag.
