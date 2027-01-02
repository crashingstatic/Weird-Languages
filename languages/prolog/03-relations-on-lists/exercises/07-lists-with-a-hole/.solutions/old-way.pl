:- module(a03_lists_with_a_hole,
          [empty_queue/1, add_last/3, take_first/3, contents/2, followed_by/3]).

% The old way: without mutation, make a copy with the new item at the end.
empty_queue([]).

add_last(X, Queue0, Queue) :- append(Queue0, [X], Queue).

take_first(X, [X|Queue], Queue).

contents(Queue, Queue).

followed_by(Queue1, Queue2, Queue) :- append(Queue1, Queue2, Queue).
