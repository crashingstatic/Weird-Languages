:- use_module(exercise(06/10)).

question("When do things happen if there are no rules?", earliest([a, b], [], Ts),
         bag(Ts, [[a-0, b-0]])).
question("When does b happen, if a is at 10 or later?", earliest([a, b], [from(a, 10)], Ts),
         bag(Ts, [[a-10, b-10]])).
question("When does tea finish, if water takes 4 minutes and tea 3?",
         earliest([start, boiling, ready],
                  [at_least(start, boiling, 4), at_least(boiling, ready, 3)], Ts),
         bag(Ts, [[start-0, boiling-4, ready-7]])).
question("Can it be ready after 6 minutes?",
         earliest([start, boiling, ready],
                  [at_least(start, boiling, 4), at_least(boiling, ready, 3), until(ready, 6)], _),
         no).
question("When do you mix, if the oven is hot at 30?",
         earliest([mix, bake], [from(bake, 30), at_most(mix, bake, 10)], Ts),
         bag(Ts, [[mix-20, bake-30]])).
question("When do you shop, if you also need to mix soon after that?",
         earliest([shop, mix, bake, eat],
                  [from(bake, 30), at_most(mix, bake, 10), at_most(shop, mix, 15),
                   at_least(bake, eat, 45)],
                  Ts),
         bag(Ts, [[shop-5, mix-20, bake-30, eat-75]])).
question("What if you have to mix before minute 15?",
         earliest([mix, bake], [from(bake, 30), at_most(mix, bake, 10), until(mix, 15)], _), no).
