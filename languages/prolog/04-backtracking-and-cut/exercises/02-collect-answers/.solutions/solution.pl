:- module(a04_collect_answers, [prices/1, how_many/2, total_price/1, cheapest/1]).

% drink(Name, Price)
drink(tea, 3).
drink(coffee, 4).
drink(juice, 5).
drink(water, 2).
drink(cocoa, 4).

prices(Prices) :- findall(Price, drink(_, Price), Prices).

how_many(Max, N) :- findall(Name, ( drink(Name, Price), Price =< Max ), Names), length(Names, N).

total_price(Total) :- prices(Prices), sum_list(Prices, Total).

% Inside findall, the drink has a name of its own. If that were Name, cheapest(tea) would only look
% at tea, and there's nothing cheaper among the teas.
cheapest(Name) :- findall(Price-Name0, drink(Name0, Price), Pairs), msort(Pairs, [_-Name|_]).
