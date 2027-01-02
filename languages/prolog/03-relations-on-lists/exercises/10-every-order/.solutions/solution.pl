:- module(a03_every_order, [next_step/3, every_order/2, balance/3, loses_money/3]).

% next_step(+Threads, ?Step, ?Rest): one thread takes its next step.
next_step([[Step|Steps]|Threads], Step, [Steps|Threads]).
next_step([Thread|Threads], Step, [Thread|Rest]) :- next_step(Threads, Step, Rest).

% The scheduler is a choice that Prolog can take back. A known Order makes the choice for it.
every_order(Threads, []) :- finished(Threads).
every_order(Threads, [Step|Order]) :- next_step(Threads, Step, Rest), every_order(Rest, Order).

finished([]).
finished([[]|Threads]) :- finished(Threads).

% What each person remembers is a list of Who-Balance, with the newest in front.
balance(Order, Start, End) :- balance(Order, [], Start, End).

balance([], _, End, End).
balance([read(Who)|Order], Memory, Now, End) :- balance(Order, [Who-Now|Memory], Now, End).
balance([write(Who, Amount)|Order], Memory, _, End) :-
    remembers(Memory, Who, Seen),
    Now is Seen + Amount,
    balance(Order, Memory, Now, End).

% Only the newest entry for a person counts.
remembers([Who-Seen|_], Who, Seen).
remembers([Other-_|Memory], Who, Seen) :- dif(Who, Other), remembers(Memory, Who, Seen).

loses_money(Threads, Start, Order) :-
    every_order(Threads, Order),
    amounts(Order, Sum),
    balance(Order, Start, End),
    End < Start + Sum.

amounts([], 0).
amounts([read(_)|Order], Sum) :- amounts(Order, Sum).
amounts([write(_, Amount)|Order], Sum) :- amounts(Order, Sum0), Sum is Sum0 + Amount.
