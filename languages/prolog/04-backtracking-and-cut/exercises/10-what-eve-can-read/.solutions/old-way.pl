:- module(a04_what_eve_can_read, [opened/2, readable/2, can_make/2]).

% The old way: go through the messages, and open each one with the keys that we have so far.
opened(Heard, Known) :- foldl(learn, Heard, [], Known).

learn(Message, Known0, Known) :-
    Known1 = [Message|Known0],
    (   Message = pair(X, Y) -> learn(X, Known1, Known2), learn(Y, Known2, Known)
    ;   Message = enc(M, pk(eve)) -> learn(M, Known1, Known)
    ;   Message = enc(M, Key), \+ Key = pk(_), once(builds(Known0, Key)) -> learn(M, Known1, Known)
    ;   Known = Known1 ).

readable(Heard, Message) :- opened(Heard, Known), member(Message, Known).

can_make(Heard, Message) :- opened(Heard, Known), once(builds(Known, Message)).

builds(Known, Message) :- member(Message, Known).
builds(_, Name) :- atom(Name).
builds(_, pk(_)).
builds(Known, pair(X, Y)) :- builds(Known, X), builds(Known, Y).
builds(Known, enc(M, Key)) :- builds(Known, M), builds(Known, Key).
