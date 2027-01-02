:- module(capstone_load, [load/2]).
:- use_module(exercise(03/04)).
:- use_module(exercise(05/03), [number//1]).
:- use_module(exercise(05/09)).
:- use_module(exercise(05/10)).

:- portray_text(true), set_portray_text(min_length, 1).

% load(+Text, -Result)
load(Text, Result) :-
    once(fields(Lines, 0'\n, Text)),
    (   nth1(N, Lines, Line), \+ meaning(Line, _, _, _) ->
        Result = mistake(N)
    ;   collected(Lines, Steps, Claims, Settings),
        (   unknown(Steps, Claims, Settings, Name) -> Result = unknown(Name)
        ;   Result = ok(protocol(Steps, Claims, Settings)) ) ).

collected([], [], [], []).
collected([Line|Lines], Steps, Claims, Settings) :-
    meaning(Line, Steps1, Claims1, Settings1),
    collected(Lines, Steps2, Claims2, Settings2),
    append(Steps1, Steps2, Steps), append(Claims1, Claims2, Claims),
    append(Settings1, Settings2, Settings).

% meaning(+Line, -Steps, -Claims, -Settings): the lines that are new here, and then those that
% 05/10 can read already. To 05/10, one line is a short file.
meaning(Line, [], [Claim], []) :- phrase(new_claim(Claim), Line), !.
meaning(Line, [], [], [Setting]) :- phrase(setting(Setting), Line), !.
meaning(Line, Steps, Claims, []) :- protocol(Line, ok(Steps, Claims)).

new_claim(recent(N, Who, Max)) --> "recent ", name(N), " for ", name(Who), " within ", number(Max).

setting(window(Max)) --> "window ", number(Max).
setting(servers(N)) --> "servers ", number(N).
setting(leaked(M)) --> "leaked ", message(M).

% unknown(+Steps, +Claims, +Settings, -Name): Name is used somewhere, but it can't mean anything there.
unknown(Steps, _, _, Who) :- member(Step, Steps), plays(Step, Who), \+ member(Who, ['A', 'B', 'S']).
unknown(Steps, Claims, _, Name) :-
    member(Claim, Claims), about(Claim, Who, N),
    (   \+ message_of(Who, Steps, _) -> Name = Who
    ;   N = now -> Name = N
    ;   \+ ( message_of(Who, Steps, M), part(M, N) ) -> Name = N ).
unknown(Steps, _, Settings, Name) :-
    member(leaked(M), Settings), part(M, Name), atom(Name),
    ( Name = now -> true ; \+ ( member(msg(_, _, M1), Steps), part(M1, Name) ) ).

% plays(+Step, -Who): Step needs a player with this name.
plays(msg(From, To, M), Who) :-
    ( Who = From ; Who = To ; part(M, pk(Who)) ; part(M, k(Who, _)) ; part(M, k(_, Who)) ).

% about(+Claim, -Who, -Name): Claim only makes sense if Who sends or gets something with Name in it.
about(secret(N, Who), Who, N).
about(recent(N, Who, _), Who, N).
about(trusts(Who, _, N), Who, N).
about(trusts(_, Whom, N), Whom, N).

message_of(Who, Steps, M) :- member(msg(From, To, M), Steps), ( Who = From ; Who = To ).

% part(+Message, ?Part): Part is Message, or somewhere in it.
part(M, M).
part(M, Part) :- M =.. [_|Ms], member(M1, Ms), part(M1, Part).
