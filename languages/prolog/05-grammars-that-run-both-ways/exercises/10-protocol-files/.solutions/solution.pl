:- module(a05_protocol_files, [protocol/2]).
:- use_module(exercise(03/04)).
:- use_module(exercise(05/09)).

:- portray_text(true), set_portray_text(min_length, 1).

% protocol(+Text, -Result)
protocol(Text, Result) :-
    once(fields(Lines, 0'\n, Text)),
    (   nth1(N, Lines, Line), \+ phrase(line(_), Line) ->
        Result = mistake(N)
    ;   findall(Step, ( member(Line, Lines), once(phrase(line(step(Step)), Line)) ), Steps),
        findall(Claim, ( member(Line, Lines), once(phrase(line(claim(Claim)), Line)) ), Claims),
        Result = ok(Steps, Claims) ).

% line(?Meaning): one line, without its end
line(nothing) --> [].
line(nothing) --> "#", anything.
line(step(msg(From, To, M))) --> name(From), " -> ", name(To), ": ", message(M).
line(claim(secret(N, Who))) --> "secret ", name(N), " of ", name(Who).
line(claim(trusts(Who, Whom, N))) --> name(Who), " trusts ", name(Whom), " on ", name(N).

anything --> [].
anything --> [_], anything.
