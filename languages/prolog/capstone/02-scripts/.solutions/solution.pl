:- module(capstone_scripts, [script/3]).

% script(+Steps, +Player, -Script): Script is script(Run, role(Run, Player, Names, Events)), so
% that new_run/3 from 02/10 can copy it.
script(Steps, Player, script(Run, role(Run, Player, Names, Events))) :-
    events(Steps, Player, at(Run, _), ['A'=_, 'B'=_, 'S'=server], Names, Events).

% events(+Steps, +Player, ?At, +Names0, -Names, -Events): At is at(Run, T), and T is the time of the
% last event. Names is what the player knows, after Names0 and these Steps.
events([], _, _, Names, Names, []).
events([msg(Player, _, M)|Steps], Player, at(Run, T), Names0, Names, [event(Run, T, send(Seen))|Events]) :-
    seen(M, sent(Run, T), Names0, Names1, Seen),
    events(Steps, Player, at(Run, T), Names1, Names, Events).
events([msg(_, Player, M)|Steps], Player, at(Run, _), Names0, Names, [event(Run, T, recv(Seen))|Events]) :-
    seen(M, got(Player, T), Names0, Names1, Seen),
    events(Steps, Player, at(Run, T), Names1, Names, Events).
events([msg(From, To, _)|Steps], Player, At, Names0, Names, Events) :-
    dif(From, Player), dif(To, Player),
    events(Steps, Player, At, Names0, Names, Events).

% seen(+Message, +How, +Names0, -Names, -Seen): Seen is Message, the way the player sees it. How is
% sent(Run, T) or got(Player, T).
seen(M, _, Names, Names, Seen) :- member(M=Known, Names), !, Seen = Known.
seen(now, sent(_, T), Names, Names, time(T)) :- !.
seen(now, got(_, T), Names, [now(T)=time(X)|Names], time(X)) :- !.
seen(M, How, Names, [M=Seen|Names], Seen) :- atom(M), !, new(How, M, Seen).
seen(enc(M, Key), got(Player, _), Names, [enc(M, Key)=Box|Names], Box) :- \+ opens(Player, Key), !.
seen(M, How, Names0, Names, Seen) :-
    M =.. [Kind, X, Y], !,
    seen(X, How, Names0, Names1, SeenX), seen(Y, How, Names1, Names, SeenY),
    Seen =.. [Kind, SeenX, SeenY].
seen(pk(Who), How, Names0, Names, pk(Seen)) :- seen(Who, How, Names0, Names, Seen).

% Whoever sends a name first has made it. Whoever gets it first can't know what it is.
new(sent(Run, _), Name, n(Name, Run)).
new(got(_, _), _, _).

% opens(+Player, +Key)
opens(Player, pk(Player)).
opens(Player, k(Player, _)).
opens(Player, k(_, Player)).
opens(_, Key) :- atom(Key).
opens(Player, pair(X, Y)) :- opens(Player, X), opens(Player, Y).
