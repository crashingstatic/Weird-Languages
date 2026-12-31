:- use_module(exercise(02/03)).

question("Where does the line start and end?", ends(line(point(1, 2), point(3, 4)), S, E),
         first(S-E, point(1, 2)-point(3, 4))).
question("Which line runs from a to b?", ends(Line, a, b), first(Line, line(a, b))).
question("Is a line from 2,3 to 2,9 vertical?", vertical(line(point(2, 3), point(2, 9))), yes).
question("Is a line from 2,3 to 4,3 vertical?", vertical(line(point(2, 3), point(4, 3))), no).
question("Where can a vertical line from 2,3 end?", vertical(line(point(2, 3), End)),
         first(End, point(2, _))).
question("What is the line from a to b, reversed?", reversed(line(a, b), L), first(L, line(b, a))).
question("Which line, reversed, runs from a to b?", reversed(L, line(a, b)), first(L, line(b, a))).
