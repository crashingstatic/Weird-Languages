:- module(a03_lists_with_a_hole,
          [empty_queue/1, add_last/3, take_first/3, contents/2, followed_by/3]).

% A queue is Items-Hole. Items is a list whose end is Hole.

% empty_queue(-Queue)
empty_queue(_Queue) :- ___.

% add_last(?X, +Queue0, -Queue)
add_last(_X, _Queue0, _Queue) :- ___.

% take_first(?X, +Queue0, -Queue)
take_first(_X, _Queue0, _Queue) :- ___.

% contents(+Queue, ?List)
contents(_Queue, _List) :- ___.

% followed_by(+Queue1, +Queue2, -Queue)
followed_by(_Queue1, _Queue2, _Queue) :- ___.
