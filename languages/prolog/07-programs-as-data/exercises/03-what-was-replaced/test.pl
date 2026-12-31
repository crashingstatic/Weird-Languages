:- use_module(exercise(07/03)).

question("What is x + x*2, with 5 for x?", replaced(x, 5, x + x*2, T), bag(T, [5 + 5*2])).
question("What if there's no x?", replaced(x, 5, a + 1, T), bag(T, [a + 1])).
question("Can you replace a whole part?", replaced(f(a), b, g(f(a), f(c)), T),
         bag(T, [g(b, f(c))])).
question("Can you rename a predicate in a list of goals?", replaced(p, q, [p, r, p], T),
         bag(T, [[q, r, q]])).
question("What was replaced in address(rome, via(roma))?",
         ( replaced(Old, New, address(rome, via(rome)), address(paris, via(paris))), atom(Old) ),
         bag(Old/New, [rome/paris])).
question("What was replaced by x*y in a/(x*y) + x*y?", replaced(Old, x*y, a/b + b, a/(x*y) + x*y),
         bag(Old, [b])).
question("Did one name change if both parts are different?",
         ( replaced(Old, _, pair(a, b), pair(c, d)), atom(Old) ), no).
