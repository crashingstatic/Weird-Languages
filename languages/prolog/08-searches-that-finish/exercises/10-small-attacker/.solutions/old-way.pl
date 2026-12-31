:- module(a08_small_attacker, [buildable/3, break_in/4]).
:- use_module(exercise(03/10)).
:- use_module(exercise(04/10)).

% The old way: a list of known attacks. This is the most common one, playing back what you've heard.
buildable(Heard, _, Message) :- opened(Heard, Known), member(Message, Known).

break_in([[]|_], _, _, []).
break_in(Runs, Heard, Max, [Step|Trace]) :-
    \+ Runs = [[]|_],
    next_step(Runs, Step, Rest),
    happens(Step, Heard, Heard1, Max),
    break_in(Rest, Heard1, Max, Trace).

happens(send(Message), Heard, [Message|Heard], _).
happens(recv(Message), Heard, Heard, Max) :- buildable(Heard, Max, Message).
