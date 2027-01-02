:- use_module(exercise(08/06)).

question("What can p point to after p = &x; p = &y?",
         points_to([address(p, x), address(p, y)], p, X), set(X, [x, y])).
question("And q, after p = &x; q = p?", points_to([address(p, x), copy(q, p)], q, X), set(X, [x])).
question("And r, after p = &q; q = &x; r = *p?",
         points_to([address(p, q), address(q, x), load(r, p)], r, X), set(X, [x])).
question("And q, after p = &q; r = &x; *p = r?",
         points_to([address(p, q), address(r, x), store(p, r)], q, X), set(X, [x])).
question("And q, if q = p comes before p = &x?", points_to([copy(q, p), address(p, x)], q, X),
         set(X, [x])).
question("And a, if a, b and c are copied in a circle?",
         points_to([copy(a, b), copy(b, c), copy(c, a), address(b, x), address(c, y)], a, X),
         set(X, [x, y])).
question("Which pointers can point to x?",
         points_to([load(d, p), store(p, b), address(p, a), address(b, x), copy(c, d),
                    address(e, y)],
                   P,
                   x),
         set(P, [a, b, c, d])).
question("Can p point to y, if nothing says so?",
         points_to([address(p, x), copy(p, q), copy(q, p)], p, y), no).
