:- module(a03_street_of_holes, [short_street/1, long_street/1]).
:- use_module(exercise(03/01)).
:- use_module(exercise(03/03)).

% Every line is a clue. At the start the street is nothing but holes, and each clue says "somewhere in
% this street there's a house like this", which fills in part of one. If that turns out to be the wrong
% house, Prolog comes back and tries the next.

short_street(Houses) :-
    Houses = [_, _, _],
    in_list(house(red, english, _), Houses),
    in_list(house(_, spanish, jaguar), Houses),
    neighbors(house(_, _, snail), house(_, japanese, _), Houses),
    neighbors(house(_, _, snail), house(blue, _, _), Houses),
    Houses = [house(_, spanish, _)|_],
    in_list(house(_, _, zebra), Houses),
    in_list(house(green, _, _), Houses).

long_street(Houses) :-
    Houses = [_, _, _, _, _],
    in_list(home(red, english, _, _, _), Houses),
    in_list(home(_, spanish, dog, _, _), Houses),
    in_list(home(green, _, _, coffee, _), Houses),
    in_list(home(_, ukrainian, _, tea, _), Houses),
    neighbors(home(ivory, _, _, _, _), home(green, _, _, _, _), Houses),
    in_list(home(_, _, snails, _, violin), Houses),
    in_list(home(yellow, _, _, _, piano), Houses),
    Houses = [_, _, home(_, _, _, milk, _), _, _],
    Houses = [home(_, norwegian, _, _, _)|_],
    next_to(home(_, _, _, _, drums), home(_, _, fox, _, _), Houses),
    next_to(home(_, _, _, _, piano), home(_, _, horse, _, _), Houses),
    in_list(home(_, _, _, juice, flute), Houses),
    in_list(home(_, japanese, _, _, harp), Houses),
    next_to(home(_, norwegian, _, _, _), home(blue, _, _, _, _), Houses),
    in_list(home(_, _, _, water, _), Houses),
    in_list(home(_, _, zebra, _, _), Houses).

next_to(A, B, Houses) :- neighbors(A, B, Houses).
next_to(A, B, Houses) :- neighbors(B, A, Houses).
