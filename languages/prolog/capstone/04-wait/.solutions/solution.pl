:- module(capstone_wait, [possible/2]).
:- use_module(exercise(07/10)).

:- set_prolog_flag(occurs_check, true).

% possible(+Goals, -Waiting): Goals are make(Message, Pieces).
possible(Goals, Waiting) :- solve_waiting(capstone_wait, Goals, Waiting).

waits_for(make(M, _), M).

% make(?Message, +Pieces): the rules for solve_waiting. Pieces come from milestone 3.
make(M, Pieces) :- has(Pieces, M).
make(pair(X, Y), Pieces) :- make(X, Pieces), make(Y, Pieces).
make(enc(X, Key), Pieces) :- make(X, Pieces), make(Key, Pieces).
make(alice, _).
make(bob, _).
make(eve, _).
make(server, _).
make(pk(_), _).
make(time(_), _).
make(k(eve, _), _).
make(k(_, eve), _).

% The `=` matters. `clause`, which finds these rules, doesn't do the occurs check, but `=` does.
has([X|_], M) :- X = M.
has([_|Pieces], M) :- has(Pieces, M).
