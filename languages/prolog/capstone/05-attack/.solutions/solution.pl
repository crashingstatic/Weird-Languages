:- module(capstone_attack, [play/2, learned/2]).
:- use_module(exercise(03/10), [next_step/3]).
:- use_module(exercise(04/08), [shortest/3]).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/3)).
:- use_module(exercise(capstone/4)).

% play(+Protocol, -Play)
play(protocol(Steps, _, Settings), play(Roles, Trace, Left, Waiting)) :-
    findall(Cast, cast(Steps, Settings, Cast), Casts),
    most_accepted(Casts, Max),
    leaked(Settings, Old),
    shortest(Max, Accepted, ( member(Roles, Casts),
                              Roles = [role(_, _, _, Alice), role(_, _, _, Bob)|Servers],
                              go(Accepted, [Old, Alice, Bob], Servers, [], [], Trace, Left, Waiting) )).

most_accepted([Roles|_], Max) :-
    findall(M, ( member(role(_, _, _, Events), Roles), member(event(_, _, recv(M)), Events) ), Ms),
    length(Ms, Max).

% go(?Accepted, +Threads, +Servers, +Heard, +Waiting0, -Trace, -Left, -Waiting): Accepted is a list
% with one item for each message that a player accepts. Servers haven't started yet.
go(Accepted, Threads0, Servers0, Heard, Waiting0, Trace, Left, Waiting) :-
    (   next_step(Threads0, Event, Threads), Event = event(_, _, send(M)) ->
        % Eve loses nothing if players send as soon as they can.
        Trace = [Event|Trace1],
        go(Accepted, Threads, Servers0, [M|Heard], Waiting0, Trace1, Left, Waiting)
    ;   Accepted = [] ->
        Trace = [], Left = Threads0, Waiting = Waiting0
    ;   Accepted = [Event|Accepted1], Trace = [Event|Trace1],
        turn(Threads0, Servers0, Event, Threads, Servers, New),
        Event = event(_, _, recv(M)),
        pieces(Heard, Pieces),
        possible([make(M, Pieces)|Waiting0], Waiting1),
        know_the_players(New),
        go(Accepted1, Threads, Servers, Heard, Waiting1, Trace1, Left, Waiting) ).

% turn(+Threads0, +Servers0, -Event, -Threads, -Servers, -New): someone goes on, or a server
% starts. Servers that haven't started are all the same, so it's always the first one.
turn(Threads0, Servers, Event, Threads, Servers, []) :- next_step(Threads0, Event, Threads).
turn(Threads, [Server|Servers], Event, [Events|Threads], Servers, [Server]) :-
    Server = role(_, _, _, [Event|Events]).

know_the_players([]).
know_the_players([Server]) :-
    value('A', Server, A), member(A, [alice, bob, eve]),
    value('B', Server, B), member(B, [alice, bob, eve]).

% learned(+Claim, +Play)
learned(secret(N, Player), Play) :-
    Play = play(Roles, Trace, _, Waiting),
    member(Role, Roles), Role = role(Run, Player, _, _), honest(Role), value(N, Role, Value),
    ( finished(Role, Play) -> true ; Value == n(N, Run) ),
    heard(Trace, Heard), pieces(Heard, Pieces),
    once(possible([make(Value, Pieces)|Waiting], _)).
