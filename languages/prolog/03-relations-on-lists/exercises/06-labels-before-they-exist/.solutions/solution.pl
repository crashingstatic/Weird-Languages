:- module(a03_labels_before_they_exist, [assemble/2]).

% A line of a program is Label-Instruction, or none-Instruction.

% `Labels` is a list of holes at first. Each line fills in its own label, and each jump looks one
% up, filled or not. It doesn't matter which happens first.

% assemble(?Program, ?Code)
assemble(Program, Code) :-
    same_length(Program, Code),
    same_length(Program, Labels),
    lines(Program, Labels, Labels, Code).

% lines(?Program, ?LabelsOfTheseLines, ?AllLabels, ?Code)
lines([], [], _, []).
lines([Label-Instruction|Lines], [Label|Labels], All, [Coded|Code]) :-
    coded(Instruction, All, Coded),
    lines(Lines, Labels, All, Code).

coded(nop, _, nop).
coded(add(N), _, add(N)).
coded(jump(Label), All, jump(Address)) :- target(Label, All, Address).
coded(jump_if_zero(Label), All, jump_if_zero(Address)) :- target(Label, All, Address).

target(Label, All, Address) :- dif(Label, none), nth0(Address, All, Label).
