:- use_module(exercise(04/08)).

door(a, b).    door(b, c).    door(c, a).    door(c, d).    door(d, e).    door(a, d).

route(Room, Room, []).
route(From, To, [Next|Path]) :- door(From, Next), route(Next, To, Path).

after([], Jugs, Jugs).
after([M|Ms], Jugs0, Jugs) :- move(Jugs0, M, Jugs1), after(Ms, Jugs1, Jugs).

question("Which is the shortest of three lists?", shortest(L, member(L, [[a, b], [c], [d, e, f]])),
         first(L, [c])).
question("Do the longer ones come after it?", shortest(3, L, member(L, [[a, b], [c], [d, e, f]])),
         list(L, [[c], [a, b], [d, e, f]])).
question("Which is the shortest route from a to e?", shortest(Path, route(a, e, Path)),
         first(Path, [d, e])).
question("Which routes from a to e have at most 5 steps?", shortest(5, Path, route(a, e, Path)),
         list(Path, [[d, e], [b, c, d, e], [b, c, a, d, e]])).
question("Is there a route from e to a with at most 4 steps?", shortest(4, Path, route(e, a, Path)),
         no).
question("What can you do with 1 and 4 gallons in the jugs?", move(jugs(1, 4), Move, Jugs),
         set(Move-Jugs,
             [fill(small)-jugs(3, 4), fill(big)-jugs(1, 5), empty(small)-jugs(0, 4),
              empty(big)-jugs(1, 0), pour(small, big)-jugs(0, 5), pour(big, small)-jugs(3, 2)])).
question("How do you measure 2 gallons?", measure(2, Moves),
         first(Moves, [fill(big), pour(big, small)])).
question("How many moves does it take to measure 4 gallons?",
         ( measure(4, Moves), length(Moves, N) ), first(N, 6)).
question("Do these moves work?",
         ( measure(4, Moves), after(Moves, jugs(0, 0), Jugs), arg(_, Jugs, 4) ), first(x, x)).
