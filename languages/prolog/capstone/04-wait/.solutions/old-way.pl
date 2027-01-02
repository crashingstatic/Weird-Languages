:- module(capstone_wait, [possible/2]).
:- use_module(exercise(08/10), [buildable/3]).

% The familiar way: make a message, and see whether it fits. This is what 08/10 did.

% possible(+Goals, -Waiting): nothing ever waits.
possible([], []).
possible([make(M, Pieces)|Goals], []) :-
    append(Pieces, [alice, bob, eve, server, pk(alice), pk(bob), pk(eve), k(eve, server)], Heard),
    buildable(Heard, 5, M),
    possible(Goals, []).
