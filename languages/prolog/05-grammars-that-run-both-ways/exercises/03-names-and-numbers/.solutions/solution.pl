:- module(a05_names_and_numbers, [number//1, name//1, setting//1]).

:- portray_text(true), set_portray_text(min_length, 1).

digit(D) --> [Code], { between(0'0, 0'9, Code), D is Code - 0'0 }.

digits([D|Ds]) --> digit(D), digits(Ds).
digits([D]) --> digit(D).

number(N) --> digits(Ds), { value(Ds, 0, N) }.

% value(+Digits, +SoFar, -N)
value([], N, N).
value([D|Ds], N0, N) :- N1 is N0 * 10 + D, value(Ds, N1, N).

letter(Code) --> [Code], { between(0'a, 0'z, Code) }.

% more(-Codes): letters and digits, maybe none
more([C|Cs]) --> letter_or_digit(C), more(Cs).
more([]) --> [].

letter_or_digit(C) --> letter(C).
letter_or_digit(C) --> [C], { between(0'0, 0'9, C) }.

name(Name) --> letter(C), more(Cs), { atom_codes(Name, [C|Cs]) }.

setting(Name = N) --> name(Name), "=", number(N).
