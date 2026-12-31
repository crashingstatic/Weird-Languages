:- use_module(exercise(07/04)).
:- use_module(programs, []).

question("Who are Cat's children, with depth 1?", solve_within(1, programs, parent(cat, X)),
         set(X, [ann, bob])).
question("Is a fact too deep for depth 0?", solve_within(0, programs, parent(cat, _)), no).
question("Whose ancestor is Cat, with depth 2?", solve_within(2, programs, ancestor(cat, D)),
         set(D, [ann, bob])).
question("Whose ancestor is Eve, with depth 5?", solve_within(5, programs, ancestor(eve, D)),
         set(D, [dan, cat, ann, bob, zoe])).
question("Whose ancestor is Eve, with depth 3?", solve_within(3, programs, ancestor(eve, D)),
         set(D, [dan, cat])).
question("Is Zoe an ancestor of Eve?", solve_within(8, programs, ancestor(zoe, eve)), no).
question("Where can you go from Paris, on a map with a circle?",
         solve_within(5, programs, reachable(paris, X)), set(X, [paris, lyon, milan, rome])).
question("Which families have five generations, with depth 2?",
         solve_within(2, programs, family(F)), bag(F, [[eve, dan, cat, ann, zoe]])).
