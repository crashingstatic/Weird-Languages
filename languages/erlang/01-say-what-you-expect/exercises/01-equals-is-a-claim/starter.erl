-module(equals_is_a_claim).
-export([paid_by/1, own_order/1, must_be/2, send_to/2]).

%% Replace each ?___. PROBLEM.md shows what an order looks like.

%% How it was paid. An unpaid order stops the program.
paid_by(Order) ->
    ?___ = Order,
    How.

%% Who bought it for themselves. A present for someone else stops the program.
own_order(Order) ->
    ?___ = Order,
    Who.

%% ok, if this is order number Number. Any other order stops the program.
must_be(Number, Order) ->
    ?___ = Order,
    ok.

%% The same order, but it goes to Name.
send_to(Name, Order) ->
    ?___ = Order,
    ?___.
