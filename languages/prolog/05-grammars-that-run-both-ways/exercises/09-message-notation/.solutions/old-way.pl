:- module(a05_message_notation, [message//1, name//1]).

:- portray_text(true), set_portray_text(min_length, 1).

name(Name) --> { nonvar(Name), atom(Name), atom_codes(Name, Codes) }, name_codes(Codes).
name(Name) --> { var(Name) }, name_codes(Codes), { atom_codes(Name, Codes) }.

name_codes([C]) --> name_code(C).
name_codes([C|Cs]) --> name_code(C), name_codes(Cs).

name_code(C) --> [C], { code_type(C, alnum) }.

% The old way: split at the commas, and look at each part.
message(M, Codes, []) :- is_list(Codes), atom_codes(Text, Codes), once(parse(Text, M)).

parse(Text, enc(M, Key)) :-
    atom_concat('{', Text1, Text), last_brace(Text1, Inside, KeyText), parse(Inside, M),
    parse_key(KeyText, Key).
parse(Text, M) :-
    atomic_list_concat(Parts, ', ', Text), Parts = [_, _|_], maplist(parse, Parts, Ms),
    in_pairs(Ms, M).
parse(Text, Text) :- atom_codes(Text, Codes), phrase(name_codes(_), Codes).

last_brace(Text, Before, After) :-
    atomic_list_concat(Parts, '}', Text), append(Front, [After], Parts),
    atomic_list_concat(Front, '}', Before).

in_pairs([M], M).
in_pairs([X, Y|Ms], pair(X, M)) :- in_pairs([Y|Ms], M).

parse_key(Text, pk(Owner)) :- atom_concat('pk(', Text1, Text), atom_concat(Owner, ')', Text1).
parse_key(Text, k(A, B)) :-
    atom_concat('k(', Text1, Text), atom_concat(Text2, ')', Text1),
    atomic_list_concat([A, B], ',', Text2).
parse_key(Text, Text) :- atom_codes(Text, Codes), phrase(name_codes(_), Codes).
