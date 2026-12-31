:- module(a02_same_or_could_be, [same_description/2, could_be/2, ruled_out/2, other_bag/2]).

% A description is bag(Color, Size, Tag), with a hole for each unknown part.

% same_description(?A, ?B): identical right now, including the unknown parts
same_description(A, B) :- A == B.

% could_be(?Description, ?Bag): they could turn out to be the same. Fills no holes.
% \+ throws away whatever its goal filled in. Two of them give "yes" without the side effect.
could_be(Description, Bag) :- \+ \+ Description = Bag.

% ruled_out(?Description, ?Bag): they can never be the same
ruled_out(Description, Bag) :- \+ Description = Bag.

% other_bag(?Description, ?Bag): they are different, now and whatever we learn later
other_bag(Description, Bag) :- dif(Description, Bag).
