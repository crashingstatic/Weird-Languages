:- use_module(exercise(04/02)).

question("What are the prices?", prices(Ps), first(Ps, [3, 4, 5, 2, 4])).
question("How many drinks cost at most 4?", how_many(4, N), first(N, 4)).
question("How many drinks cost at most 1?", how_many(1, N), first(N, 0)).
question("What does one of each cost?", total_price(T), first(T, 18)).
question("What's the cheapest drink?", cheapest(Name), set(Name, [water])).
question("Is tea the cheapest drink?", cheapest(tea), no).
