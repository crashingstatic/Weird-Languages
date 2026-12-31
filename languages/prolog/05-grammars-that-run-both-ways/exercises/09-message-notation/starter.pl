:- module(a05_message_notation, [message//1, name//1]).

:- portray_text(true), set_portray_text(min_length, 1).

% name(?Name): one or more letters or digits
name(Name) --> { nonvar(Name), atom(Name), atom_codes(Name, Codes) }, name_codes(Codes).
name(Name) --> { var(Name) }, name_codes(Codes), { atom_codes(Name, Codes) }.

name_codes([C]) --> name_code(C).
name_codes([C|Cs]) --> name_code(C), name_codes(Cs).

name_code(C) --> [C], { code_type(C, alnum) }.

% TASK: write the grammar rule message(M).
