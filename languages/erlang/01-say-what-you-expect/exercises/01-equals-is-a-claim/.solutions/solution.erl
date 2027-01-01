-module(equals_is_a_claim).
-export([city/1, paid_by/1, own_order/1, must_be/2]).

%% The city that it goes to.
city(Order) ->
    {order, _, _, {ship_to, _, {_, City}}, _} = Order,
    City.

%% How it was paid. An unpaid order stops the program.
paid_by(Order) ->
    {order, _, _, _, {paid, How}} = Order,
    How.

%% Who bought it for themselves. Saying the name twice is the whole comparison.
own_order(Order) ->
    {order, _, {buyer, Who}, {ship_to, Who, _}, _} = Order,
    Who.

%% ok, if this is order number Number. It already has a value, so here it's a demand.
must_be(Number, Order) ->
    {order, Number, _, _, _} = Order,
    ok.
