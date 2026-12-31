:- module(capstone_plays, [cast/3, leaked/2, value/3, honest/1, finished/2, heard/2]).
% Given: who takes part in a play, and questions about a play. It uses your milestone 2.
%
% A role is role(Run, Player, Names, Events), from milestone 2. A play is
% play(Roles, Trace, Left, Waiting):
%   Roles     everyone who takes part
%   Trace     what has happened, in order. Each item is event(Run, T, send(M)) or
%             event(Run, T, recv(M)).
%   Left      for each run that has started, the list of events that haven't happened
%   Waiting   the goals that milestone 4 has left open

:- use_module(exercise(02/10), [new_run/3]).
:- use_module(exercise(capstone/2)).

% cast(+Steps, +Settings, -Roles): one run of Alice, one of Bob, and the servers, in this order.
% Alice calls Bob or Eve. Bob believes that Alice is calling.
cast(Steps, Settings, [Alice, Bob|Servers]) :-
    member(Partner, [bob, eve]),
    role(Steps, 'A', 1, alice, Partner, Alice),
    role(Steps, 'B', 2, alice, bob, Bob),
    findall(Server, ( server_run(Steps, Settings, Run), role(Steps, 'S', Run, _, _, Server) ),
            Servers).

role(Steps, Player, Run, A, B, Role) :-
    script(Steps, Player, Script), new_run(Script, Run, Role),
    value('A', Role, A), value('B', Role, B).

server_run(Steps, Settings, Run) :-
    once(( member(msg(From, To, _), Steps), ( From = 'S' ; To = 'S' ) )),
    ( member(servers(N), Settings) -> true ; N = 1 ),
    Last is N + 2, between(3, Last, Run).

% leaked(+Settings, -Events): the leaked messages. Alice has sent them in an older run.
leaked(Settings, Events) :-
    findall(msg('A', 'B', M), member(leaked(M), Settings), Steps),
    role(Steps, 'A', old, alice, bob, role(_, _, _, Events)).

% value(+Name, +Role, -Value): what this player saw for a name in the file
value(Name, role(_, _, Names, _), Value) :- member(Name=Value0, Names), !, Value = Value0.

% honest(+Role): this player isn't talking to Eve.
honest(Role) :- value('A', Role, A), A \== eve, value('B', Role, B), B \== eve.

% finished(+Role, +Play): nothing is left to do in this role.
finished(role(Run, _, _, _), play(_, _, Left, _)) :- \+ member([event(Run, _, _)|_], Left).

% heard(+Trace, -Heard): everything that was sent
heard(Trace, Heard) :- sent(Trace, [], Heard).

sent([], Heard, Heard).
sent([event(_, _, send(M))|Trace], Heard0, Heard) :- sent(Trace, [M|Heard0], Heard).
sent([event(_, _, recv(_))|Trace], Heard0, Heard) :- sent(Trace, Heard0, Heard).
