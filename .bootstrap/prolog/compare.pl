% Compare the capstone's reference solution with brute.py, an independent and slower attack finder
% that shares no code with it. From the root of the repo:
%
%   python3 .bootstrap/prolog/brute.py 1 300 > random.txt          # seed, how many protocols
%   swipl -f none -g main -t halt .bootstrap/prolog/compare.pl -- random.txt
%
% Both must say the same about every protocol, every attack must pass milestone 8's `real`, and
% `explain` must have something to say about every message that's accepted.

:- prolog_load_context(directory, Here),
   atom_concat(Here, '/../../languages/prolog/course/kit.pl', Kit),
   consult(Kit), assertz(kit:setting(use_solutions(all))).
:- use_module(exercise(capstone/1)).
:- use_module(exercise(capstone/7)).
:- use_module(exercise(capstone/8)).
:- use_module(library(readutil)).

main :-
    current_prolog_flag(argv, Argv), last(Argv, File),
    read_file_to_string(File, Text, []), split_string(Text, "\n", "", Lines),
    findall(R, ( member(Line, Lines), Line \== "", compared(Line, R) ), Results),
    length(Results, N),
    maplist(count(Results), [different, not_real, refused, slow], [D, U, R, S]),
    format("~w compared: ~w differ, ~w attacks aren't real, ~w refused, ~w too slow~n", [N, D, U, R, S]),
    ( D + U + R + S =:= 0, N > 0 -> true ; halt(1) ).

count(Results, What, N) :- findall(x, member(What, Results), Xs), length(Xs, N).

% compared(+Line, -Result): brute.py prints "broken" or "none", a |, and the protocol's lines with ;.
compared(Line, Result) :-
    split_string(Line, "|", "", [Want, Body]), split_string(Body, ";", " ", Parts),
    atomic_list_concat(Parts, '\n', Text), atom_codes(Text, Codes),
    (   load(Codes, ok(Protocol)) -> verdict(Protocol, Got), result(Want, Got, Result)
    ;   Result = refused ),
    ( Result == same -> true ; format("~w: ~s (brute.py says ~s)~n", [Result, Body, Want]) ).

result(_, slow, slow) :- !.
result(_, not_real, not_real) :- !.
result(Want, Got, Result) :- ( atom_string(Got, Want) -> Result = same ; Result = different ).

verdict(Protocol, Verdict) :-
    Protocol = protocol(_, [Claim], _),
    catch(kit:within(5, ( attack(Protocol, Claim, Play) -> Found = yes ; Found = no )),
          time_limit_exceeded, Found = slow),
    (   Found == yes -> ( real(Claim, Play), explained(Play) -> Verdict = broken ; Verdict = not_real )
    ;   Found == no -> Verdict = none
    ;   Verdict = slow ).

explained(Play) :-
    Play = play(_, Trace, _, _),
    findall(N, ( nth1(N, Trace, event(_, _, recv(_))), \+ explain(Play, N, _) ), []).

% `main` isn't a directive, because a time limit can't interrupt a file that's still loading.
