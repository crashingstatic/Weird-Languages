:- module(a04_collect_answers, [prices/1, how_many/2, total_price/1, cheapest/1]).

% drink(Name, Price)
drink(tea, 3).
drink(coffee, 4).
drink(juice, 5).
drink(water, 2).
drink(cocoa, 4).

prices(Prices) :- findall(Price, ___, Prices).

% TASK: collect the drinks that cost at most Max. Then count them.
how_many(Max, N) :- findall(Name, ___, Names), length(Names, N).

total_price(Total) :- ___.

% TASK: collect Price-Name for each drink, sort them, and take the first.
cheapest(Name) :- findall(___, drink(Name0, Price), Pairs), msort(Pairs, [___|_]).
