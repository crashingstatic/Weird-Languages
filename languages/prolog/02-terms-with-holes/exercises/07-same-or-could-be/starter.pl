:- module(a02_same_or_could_be, [same_description/2, could_be/2, ruled_out/2, other_bag/2]).

% A description is bag(Color, Size, Tag), with a hole for each unknown part.

% same_description(?A, ?B): identical right now, including the unknown parts
same_description(_A, _B) :- ___.

% could_be(?Description, ?Bag): they could turn out to be the same. Fills no holes.
could_be(_Description, _Bag) :- ___.

% ruled_out(?Description, ?Bag): they can never be the same
ruled_out(_Description, _Bag) :- ___.

% other_bag(?Description, ?Bag): they are different, now and whatever we learn later
other_bag(_Description, _Bag) :- ___.
