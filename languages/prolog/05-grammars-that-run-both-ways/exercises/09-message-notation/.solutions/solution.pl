:- module(a05_message_notation, [message//1, name//1]).

:- portray_text(true), set_portray_text(min_length, 1).

% name(?Name): one or more letters or digits
name(Name) --> { nonvar(Name), atom(Name), atom_codes(Name, Codes) }, name_codes(Codes).
name(Name) --> { var(Name) }, name_codes(Codes), { atom_codes(Name, Codes) }.

name_codes([C]) --> name_code(C).
name_codes([C|Cs]) --> name_code(C), name_codes(Cs).

name_code(C) --> [C], { code_type(C, alnum) }.

% message(?M). Only the right side of a pair can be a pair without parentheses. That's what makes
% the text of each term unique.
message(pair(X, Y)) --> left(X), ", ", message(Y).
message(M) --> single(M).

left(pair(X, Y)) --> in_parentheses(pair(X, Y)).
left(M) --> single(M).

% single(?M): anything that isn't a pair
single(enc(M, Key)) --> "{", message(M), "}", key(Key).
single(Name) --> name(Name).

in_parentheses(pair(X, Y)) --> "(", message(pair(X, Y)), ")".

key(pk(Owner)) --> "pk(", name(Owner), ")".
key(k(A, B)) --> "k(", name(A), ",", name(B), ")".
key(pair(X, Y)) --> in_parentheses(pair(X, Y)).
key(Name) --> name(Name).
