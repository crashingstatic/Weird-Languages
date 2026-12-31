:- module(a05_names_and_numbers, [number//1, name//1, setting//1]).

:- portray_text(true), set_portray_text(min_length, 1).

digit(D) --> [Code], { between(0'0, 0'9, Code), D is Code - 0'0 }.

digits([D|Ds]) --> digit(D), digits(Ds).
digits([D]) --> digit(D).

number(N) --> digits(Ds), { value(Ds, 0, N) }.

% value(+Digits, +SoFar, -N)
value([], N, N).
% TASK: work out the value with one more digit.
value([D|Ds], N0, N) :- ___, value(Ds, N1, N).

% TASK: one small letter. Its meaning is its code.
letter(Code) --> [Code], { ___ }.

% TASK: one or more letters, like digits.
letters([C|Cs]) --> ___.
letters([C]) --> ___.

% TASK: turn the codes into an atom.
name(Name) --> letters(Cs), { ___ }.

% TASK: a name, an equals sign, and a number.
setting(Name = N) --> ___.
