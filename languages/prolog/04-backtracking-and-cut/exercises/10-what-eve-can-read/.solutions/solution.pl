:- module(a04_what_eve_can_read, [opened/2, readable/2, can_make/2]).

% One step at a time: find something new, add it, and look again. The `->` is safe, since
% everything here is known, and since it doesn't matter which new thing we find first.

% opened(+Heard, -Known)
opened(Heard, Known) :-
    (   something_new(Heard, New) -> opened([New|Heard], Known)
    ;   Known = Heard ).

something_new(Known, Part) :-
    member(Message, Known), part(Message, Known, Part), \+ member(Part, Known).

% part(+Message, +Known, -Part): Eve can take Part out of Message, if she knows this much.
part(pair(X, _), _, X).
part(pair(_, Y), _, Y).
part(enc(M, Key), Known, M) :- opens(Key, Known).

opens(pk(eve), _).
opens(Key, Known) :- \+ Key = pk(_), once(builds(Known, Key)).

% readable(+Heard, ?Message)
readable(Heard, Message) :- opened(Heard, Known), member(Message, Known).

% can_make(+Heard, +Message)
can_make(Heard, Message) :- opened(Heard, Known), once(builds(Known, Message)).

% builds(+Known, +Message): Known has been opened already.
builds(Known, Message) :- member(Message, Known).
builds(_, Name) :- atom(Name).
builds(_, pk(_)).
builds(Known, pair(X, Y)) :- builds(Known, X), builds(Known, Y).
builds(Known, enc(M, Key)) :- builds(Known, M), builds(Known, Key).
