-module(equals_is_a_claim).
-export([paid_by/1, own_order/1, must_be/2, send_to/2]).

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

%% The same order, but it goes to Name. With Name in the first line, only Name's own orders fit.
send_to(Name, Order) ->
    {order, Number, Buyer, {ship_to, _, Address}, Payment} = Order,
    {order, Number, Buyer, {ship_to, Name, Address}, Payment}.
