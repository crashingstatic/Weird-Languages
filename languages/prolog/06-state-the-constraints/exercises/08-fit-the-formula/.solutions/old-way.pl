:- module(a06_fit_the_formula, [price/3, explains/2, next_order/2]).

:- use_module(library(clpfd)).

price(rule(Each, From, Off), N, Price) :-
    [Each, From, Off, N, Price] = Known, ( ground([Each, From, Off, N]) -> true ; Known = [] ),
    ( N < From -> Price is Each * N ; Price is Each * N - Off ).

% The old way: read the rule off the receipts. The smallest order gives the price of one, and the
% first receipt that's cheaper than expected shows the discount.
explains(rule(Each, From, Off), Receipts) :-
    msort(Receipts, [N1-Price1|_]), Each is Price1 // N1,
    member(From-Price, Receipts), Off is Each * From - Price, Off > 0, !.

next_order(Receipts, N) :-
    explains(rule(_, From, _), Receipts), between(1, 20, N), \+ member(N-_, Receipts), N =\= From.
