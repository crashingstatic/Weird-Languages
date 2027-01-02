:- module(a04_collect_answers, [prices/1, how_many/2, total_price/1, cheapest/1]).

% drink(Name, Price)
drink(tea, 3).
drink(coffee, 4).
drink(juice, 5).
drink(water, 2).
drink(cocoa, 4).

prices(Prices) :- findall(Price, ___, Prices).

% how_many(+Max, -N): N drinks cost at most Max.
how_many(Max, N) :- findall(___, ___, Names), length(Names, N).

total_price(Total) :- ___.

% cheapest(?Name): the drink with the lowest price.
cheapest(Name) :- ___.
