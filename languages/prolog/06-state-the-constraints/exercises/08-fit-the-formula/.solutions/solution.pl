:- module(a06_fit_the_formula, [price/3, explains/2, next_order/2]).

:- use_module(library(clpfd)).

% A rule is rule(Each, From, Off).

% possible(?Rule): the limits, as constraints
possible(rule(Each, From, Off)) :- Each in 1..20, From in 2..20, Off in 1..30.

% price(?Rule, ?N, ?Price)
price(rule(Each, From, Off), N, Price) :-
    possible(rule(Each, From, Off)), N in 1..20,
    N #< From, Price #= Each * N.
price(rule(Each, From, Off), N, Price) :-
    possible(rule(Each, From, Off)), N in 1..20,
    N #>= From, Price #= Each * N - Off.

% explains(?Rule, +Receipts): each receipt narrows the three numbers a bit more.
explains(rule(Each, From, Off), Receipts) :-
    fits(Receipts, rule(Each, From, Off)),
    label([Each, From, Off]).

fits([], Rule) :- possible(Rule).
fits([N-Price|Receipts], Rule) :- price(Rule, N, Price), fits(Receipts, Rule).

% next_order(+Receipts, ?N): two rules explain everything so far, and don't agree on N.
next_order(Receipts, N) :-
    findall(Rule, explains(Rule, Receipts), Rules),
    between(1, 20, N),
    once(( member(Rule1, Rules), price(Rule1, N, Price1),
           member(Rule2, Rules), price(Rule2, N, Price2), Price1 =\= Price2 )).
