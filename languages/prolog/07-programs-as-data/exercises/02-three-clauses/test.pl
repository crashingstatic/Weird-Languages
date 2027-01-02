:- use_module(exercise(07/02)).
:- use_module(programs, []).

question("Who is Eve's child?", solve(programs, parent(eve, X)), bag(X, [dan])).
question("Who are Cat's ancestors?", solve(programs, ancestor(A, cat)), bag(A, [dan, eve])).
question("Who are Eve's descendants?", solve(programs, ancestor(eve, D)),
         bag(D, [dan, cat, ann, bob])).
question("Is Ann an ancestor of Eve?", solve(programs, ancestor(ann, eve)), no).
question("Which siblings are there?", solve(programs, siblings(A, B)),
         bag(A-B, [ann-bob, bob-ann])).
question("In which ways can you split [a, b]?", solve(programs, joined(Xs, Ys, [a, b])),
         list(Xs-Ys, [[]-[a, b], [a]-[b], [a, b]-[]])).
question("How many items are in [a, b, c]?", solve(programs, size([a, b, c], N)), bag(N, [3])).
