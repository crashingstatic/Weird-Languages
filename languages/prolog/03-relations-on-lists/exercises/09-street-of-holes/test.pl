:- use_module(exercise(03/09)).

zebra_owner(Person) :- long_street(Houses), member(home(_, Person, zebra, _, _), Houses).
water_drinker(Person) :- long_street(Houses), member(home(_, Person, _, water, _), Houses).
colors(Colors) :- long_street(Houses), findall(C, member(home(C, _, _, _, _), Houses), Colors).

question("What does the short street look like?", short_street(Houses),
         set(Houses,
             [[house(green, spanish, jaguar), house(red, english, snail),
               house(blue, japanese, zebra)]])).
question("Who has the zebra in the long street?", zebra_owner(P),
         work(3000000, set(P, [japanese]))).
question("Who drinks water in the long street?", water_drinker(P),
         work(3000000, set(P, [norwegian]))).
question("What are the colors of the long street?", colors(Cs),
         work(3000000, set(Cs, [[yellow, blue, red, ivory, green]]))).
