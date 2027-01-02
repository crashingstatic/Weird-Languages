:- module(a02_self_filling_dictionary, [look/3]).

% The old way: walk to the end. If the key isn't there, return a special value.
look(_, Dictionary, missing) :- var(Dictionary), !.
look(Key, entry(Other, Found, Rest), Value) :-
    (   Key == Other -> Value = Found
    ;   look(Key, Rest, Value) ).
