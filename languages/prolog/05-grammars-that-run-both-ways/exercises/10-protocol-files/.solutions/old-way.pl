:- module(a05_protocol_files, [protocol/2]).
:- use_module(exercise(03/04)).
:- use_module(exercise(05/09)).

:- portray_text(true), set_portray_text(min_length, 1).

% The old way: one grammar for the whole file.
protocol(Text, Result) :-
    (   phrase(file(Steps, Claims), Text) -> Result = ok(Steps, Claims)
    ;   Result = mistake(somewhere) ).

file(Steps, Claims) --> line(Meaning), more(Meaning, Steps, Claims).

more(Meaning, Steps, Claims) -->
    "\n", { add(Meaning, Steps0, Claims0, Steps, Claims) }, file(Steps0, Claims0).
more(Meaning, Steps, Claims) --> [], { add(Meaning, [], [], Steps, Claims) }.

add(nothing, Steps, Claims, Steps, Claims).
add(step(Step), Steps, Claims, [Step|Steps], Claims).
add(claim(Claim), Steps, Claims, Steps, [Claim|Claims]).

line(nothing) --> [].
line(nothing) --> "#", rest_of_line.
line(step(msg(From, To, M))) --> name(From), " -> ", name(To), ": ", message(M).
line(claim(secret(N, Who))) --> "secret ", name(N), " of ", name(Who).
line(claim(trusts(Who, Whom, N))) --> name(Who), " trusts ", name(Whom), " on ", name(N).

rest_of_line --> [C], { C \== 0'\n }, rest_of_line.
rest_of_line --> [].
