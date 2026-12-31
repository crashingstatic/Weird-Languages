% Compare the finder with brute.py. Usage: see README.md.
:- use_module(finder, except([main/0])).
:- use_module(library(readutil)).
main :-
    current_prolog_flag(argv, [File]),
    read_file_to_string(File, Text, []), split_string(Text, "\n", "", Lines),
    findall(R, ( member(L, Lines), L \== "", compared(L, R) ), Rs),
    length(Rs, N), include(==(different), Rs, Ds), include(==(unproved), Rs, Us), length(Ds, D), length(Us, U),
    format("~w compared, ~w disagree, ~w attacks fail the replay~n", [N,D,U]).
compared(Line, Result) :-
    split_string(Line, "|", "", [Want,Body]), split_string(Body, ";", " ", Parts),
    atomic_list_concat(Parts, '\n', Text), atom_codes(Text, Codes),
    once(phrase(finder:protocol(Ms, Claims), Codes)), last(Claims, Claim),
    (   call_with_time_limit(3, attack(p(Ms,Claims), Claim, Trace)) -> Got = "broken", leaks(Claims, K), ( replay(Trace, K) -> Ok = yes ; Ok = no )
    ;   Got = "none", Ok = yes ),
    (   Got \== Want -> Result = different, format("finder says ~s, brute force says ~s: ~s~n", [Got,Want,Body])
    ;   Ok == no -> Result = unproved, format("replay failed: ~s~n", [Body])
    ;   Result = same ).
