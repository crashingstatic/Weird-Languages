:- module(a03_lists_with_a_hole,
          [empty_queue/1, add_last/3, take_first/3, contents/2, followed_by/3]).

% A queue is Items-Hole. Items is a list whose end is Hole.

empty_queue(Hole-Hole).

% No recursion. The old hole becomes one more item and a new hole, in every copy of the list at
% once.
add_last(X, Items-[X|Hole], Items-Hole).

% If the items are nothing but the hole, the queue is empty. Without this check, taking from an
% empty queue would invent an item.
take_first(X, Items-Hole, Rest-Hole) :- Items \== Hole, Items = [X|Rest].

contents(Items-[], Items).

% The end of the first queue is the start of the second. That's all it takes, however long they are.
followed_by(Items-Middle, Middle-Hole, Items-Hole).
