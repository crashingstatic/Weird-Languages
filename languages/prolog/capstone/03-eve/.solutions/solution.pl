:- module(capstone_eve, [pieces/2, can_make/2]).

% This is 04/10 for messages with holes, and for more kinds of keys. Nothing here may fill in a
% hole, so all comparisons use ==.

% pieces(+Heard, -Pieces): what Eve can read, without the things that she can make from the rest
pieces(Heard, Pieces) :-
    opened(Heard, Known),
    needed(Known, Known, Needed),
    sort(Needed, Pieces).

needed([], _, []).
needed([M|Ms], Known, Needed) :-
    ( composed(Known, M) -> Needed = Needed1 ; Needed = [M|Needed1] ),
    needed(Ms, Known, Needed1).

% opened(+Heard, -Known)
opened(Heard, Known) :-
    (   something_new(Heard, New) -> opened([New|Heard], Known)
    ;   Known = Heard ).

something_new(Known, Part) :-
    member(Message, Known), nonvar(Message),
    part(Message, Known, Part), \+ has(Known, Part).

% part(+Message, +Known, -Part)
part(pair(X, _), _, X).
part(pair(_, Y), _, Y).
part(enc(M, Key), Known, M) :- opens(Key, Known).

% opens(?Key, +Known): Eve can open what's locked with Key.
opens(Key, _) :- var(Key).
opens(Key, _) :- Key == pk(eve).
opens(Key, Known) :- nonvar(Key), \+ Key = pk(_), builds(Known, Key).

% can_make(+Heard, ?Message)
can_make(Heard, Message) :- opened(Heard, Known), builds(Known, Message).

% builds(+Known, ?Message): Known has been opened already. True at most once.
builds(Known, M) :- ( has(Known, M) ; composed(Known, M) ), !.

has(Known, M) :- member(Message, Known), Message == M, !.

% composed(+Known, ?Message): Eve can make it, even if she doesn't have it as a whole.
composed(Known, M) :- ( public(M) ; nonvar(M), parts(M, X, Y), builds(Known, X), builds(Known, Y) ), !.

parts(pair(X, Y), X, Y).
parts(enc(X, Key), X, Key).

% public(?Message): everyone can make it. A hole is something that Eve chose herself.
public(M) :- var(M), !.
public(M) :- atom(M).
public(pk(_)).
public(time(_)).
public(k(A, B)) :- ( A == eve ; B == eve ), !.
