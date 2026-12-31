:- module(a02_self_filling_dictionary, [look/3]).

% A dictionary is entry(Key, Value, Rest), and Rest is another entry or a hole.

% When we reach the hole at the end, the first rule fills it with a new entry. Nobody decided
% that. It's what "make these two the same" means when one of them isn't known.

% look(+Key, ?Dictionary, ?Value): Dictionary has Value under Key.
look(Key, entry(Key, Value, _), Value).
look(Key, entry(Other, _, Rest), Value) :- dif(Key, Other), look(Key, Rest, Value).
