:- module(a08_small_attacker, [buildable/3, break_in/4]).
:- use_module(exercise(03/10)).
:- use_module(exercise(04/10)).

% buildable(+Heard, +Max, ?Message)
buildable(Heard, Max, Message) :- opened(Heard, Known), builds(Known, Max, _, Message).

% builds(+Known, +N0, -N, ?Message): N is what's left of N0.
builds(Known, N0, N, Message) :- N0 >= 1, N is N0 - 1, member(Message, Known).
builds(Known, N0, N, pair(X, Y)) :- two(Known, N0, N, X, Y).
builds(Known, N0, N, enc(X, Key)) :- two(Known, N0, N, X, Key).

% The smallest pair has size 3.
two(Known, N0, N, X, Y) :-
    N0 >= 3, N1 is N0 - 1,
    builds(Known, N1, N2, X), builds(Known, N2, N, Y).

% break_in(+Runs, +Heard, +Max, -Trace)
break_in([[]|_], _, _, []).
break_in(Runs, Heard, Max, [Step|Trace]) :-
    \+ Runs = [[]|_],
    next_step(Runs, Step, Rest),
    happens(Step, Heard, Heard1, Max),
    break_in(Rest, Heard1, Max, Trace).

% happens(?Step, +Heard0, -Heard, +Max)
happens(send(Message), Heard, [Message|Heard], _).
happens(recv(Message), Heard, Heard, Max) :- buildable(Heard, Max, Message).
