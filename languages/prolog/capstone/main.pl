:- module(capstone_main, [main/1]).
% Given: ./check --run loads this file, and calls main. It prints what your milestones find.

:- use_module(library(readutil), [read_file_to_codes/3]).
:- use_module(exercise(05/09), [message//1]).
:- use_module(exercise(capstone/1)).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/7)).
:- use_module(exercise(capstone/8)).

main(File) :-
    read_file_to_codes(File, Text, []),
    (   load(Text, Result) -> true ; Result = nothing ),
    report(Result).

report(nothing) :- format("Milestone 1 has no answer for this file.~n"), fail.
report(mistake(Line)) :- format("Line ~d isn't a step, a claim or a setting.~n", [Line]), fail.
report(unknown(Name)) :- format("There's a line about ~w that can't mean anything in this file. Is it a typo?~n", [Name]), fail.
report(ok(Protocol)) :-
    Protocol = protocol(_, Claims, _),
    ( Claims = [] -> format("This file claims nothing, so there's nothing to check.~n") ; true ),
    forall(member(Claim, Claims), report(Protocol, Claim)),
    searched(Protocol, Text),
    format("Searched: ~w.~nAn attack that needs more than that isn't found.~n", [Text]).

searched(protocol(Steps, _, Settings), Text) :-
    once(cast(Steps, Settings, [_, _|Servers])), length(Servers, N),
    (   N = 0 -> Text = 'one run of Alice, and one of Bob'
    ;   N = 1 -> Text = 'one run each of Alice, Bob and the server'
    ;   format(atom(Text), "one run of Alice, one of Bob, and ~d of the server", [N]) ).

report(Protocol, Claim) :-
    claim(Claim, Text),
    (   Protocol = protocol(Steps, _, Settings), about(Claim, Player, N),
        once(( cast(Steps, Settings, Roles), member(Role, Roles), Role = role(_, Player, _, _) )),
        \+ value(N, Role, _) ->
        format("~w: can't be checked, since ~w never sees ~w~n~n", [Text, Player, N])
    ;   attack(Protocol, Claim, Play), real(Claim, Play) ->
        format("~w: BROKEN~n", [Text]),
        copy_term(Play, Copy, _), Copy = play(_, Trace, _, _),
        findall(N1-Sources, explain(Play, N1, Sources), Explained),
        ( member(event(_, T, _), Trace), T \== 0 -> Clock = yes ; Clock = no ),
        show(Trace, 1, Copy, Clock, Explained),
        result(Claim, Copy),
        ( term_variables(Trace, [_|_]) -> format("      Where it says \"anything\", Eve can use what she likes, such as eve.~n") ; true ),
        nl
    ;   format("~w: no attack found~n~n", [Text]) ).

claim(secret(N, Who), Text) :- format(atom(Text), "secret ~w of ~w", [N, Who]).
claim(trusts(Who, Whom, N), Text) :- format(atom(Text), "~w trusts ~w on ~w", [Who, Whom, N]).
claim(recent(N, Who, Max), Text) :- format(atom(Text), "recent ~w for ~w within ~w", [N, Who, Max]).

about(secret(N, Who), Who, N).
about(recent(N, Who, _), Who, N).
about(trusts(Who, _, N), Who, N).
about(trusts(_, Whom, N), Whom, N).

show([], _, _, _, _).
show([event(Run, T, Action)|Trace], N, Play, Clock, Explained) :-
    name_of(Run, Play, Who), Action =.. [Do, M], text(M, Text),
    ( Clock = yes -> format(atom(At), "minute ~w~t~11|", [T]) ; At = '' ),
    ( Do = send -> Does = sends ; Does = accepts ),
    format(atom(Name), "~w~t~9|", [Who]), format(atom(Verb), "~w~t~8|", [Does]),
    format("~t~d~4|. ~w~w~w~w~n", [N, At, Name, Verb, Text]),
    ( Do = recv, member(N-Sources, Explained) -> uses(Sources) ; true ),
    N1 is N + 1, show(Trace, N1, Play, Clock, Explained).

name_of(old, _, 'old run') :- !.
name_of(Run, play(Roles, _, _, _), Who) :-
    member(role(Run, Player, _, _), Roles), !, value_of(Player, Run, Who).
value_of('A', _, alice).
value_of('B', _, bob).
value_of('S', Run, Who) :- N is Run - 2, format(atom(Who), "server ~d", [N]).

uses([]) :- !, format("        Eve makes this up~n").
uses(Sources) :-
    findall(X, ( member(Piece-K, Sources), text(Piece, Text), format(atom(X), "~w from ~d", [Text, K]) ), Xs),
    atomic_list_concat(Xs, ', ', All), format("        Eve uses ~w~n", [All]).

result(secret(N, Player), play(Roles, Trace, Left, _)) :-
    heard(Trace, _),
    member(Role, Roles), Role = role(Run, Player, _, _), value(N, Role, Value),
    ( finished(Role, play(Roles, Trace, Left, [])) ; Value == n(N, Run) ), !,
    text(Value, Text), format("      Eve knows ~w.~n", [Text]).
result(trusts(Who, Whom, N), _) :-
    format("      ~w is done, but there's no ~w who has talked to this ~w, with the same ~w.~n", [Who, Whom, Who, N]).
result(recent(N, Who, Max), _) :- format("      ~w is done, and ~w is more than ~w minutes old.~n", [Who, N, Max]).

% text(?Message, -Text): in the notation of the file
text(M, Text) :- plain(M, Plain), once(phrase(message(Plain), Codes)), atom_codes(Text, Codes).

plain(M, anything) :- var(M), !.
plain(n(N, Run), Name) :- !,
    ( Run == old -> atom_concat(old, N, Name) ; integer(Run), Run > 3 -> K is Run - 2, atom_concat(N, K, Name) ; Name = N ).
plain(time(T), Name) :- !, ( integer(T) -> atom_concat(minute, T, Name) ; Name = anytime ).
plain(M, Plain) :- M =.. [Kind|Parts], maplist(plain, Parts, Plains), Plain =.. [Kind|Plains].
