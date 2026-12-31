:- module(a03_street_of_holes, [short_street/1, long_street/1]).
:- use_module(exercise(03/01)).
:- use_module(exercise(03/03)).

% The old way: generate every street, and test the clues on each.
short_street(Houses) :-
    permutation([red, green, blue], [C1, C2, C3]),
    permutation([english, spanish, japanese], [P1, P2, P3]),
    permutation([snail, jaguar, zebra], [A1, A2, A3]),
    Houses = [house(C1, P1, A1), house(C2, P2, A2), house(C3, P3, A3)],
    in_list(house(red, english, _), Houses),
    in_list(house(_, spanish, jaguar), Houses),
    neighbors(house(_, _, snail), house(_, japanese, _), Houses),
    neighbors(house(_, _, snail), house(blue, _, _), Houses),
    Houses = [house(_, spanish, _)|_].

long_street(Houses) :-
    permutation([red, green, ivory, yellow, blue], [C1, C2, C3, C4, C5]),
    permutation([english, spanish, ukrainian, norwegian, japanese], [P1, P2, P3, P4, P5]),
    permutation([dog, snails, fox, horse, zebra], [A1, A2, A3, A4, A5]),
    permutation([coffee, tea, milk, juice, water], [D1, D2, D3, D4, D5]),
    permutation([violin, piano, drums, flute, harp], [I1, I2, I3, I4, I5]),
    Houses = [home(C1, P1, A1, D1, I1), home(C2, P2, A2, D2, I2), home(C3, P3, A3, D3, I3),
              home(C4, P4, A4, D4, I4), home(C5, P5, A5, D5, I5)],
    in_list(home(red, english, _, _, _), Houses),
    in_list(home(_, spanish, dog, _, _), Houses),
    in_list(home(green, _, _, coffee, _), Houses),
    in_list(home(_, ukrainian, _, tea, _), Houses),
    neighbors(home(ivory, _, _, _, _), home(green, _, _, _, _), Houses),
    in_list(home(_, _, snails, _, violin), Houses),
    in_list(home(yellow, _, _, _, piano), Houses),
    Houses = [home(_, norwegian, _, _, _), home(blue, _, _, _, _), home(_, _, _, milk, _)|_],
    next_to(home(_, _, _, _, drums), home(_, _, fox, _, _), Houses),
    next_to(home(_, _, _, _, piano), home(_, _, horse, _, _), Houses),
    in_list(home(_, _, _, juice, flute), Houses),
    in_list(home(_, japanese, _, _, harp), Houses).

next_to(A, B, Houses) :- neighbors(A, B, Houses).
next_to(A, B, Houses) :- neighbors(B, A, Houses).
