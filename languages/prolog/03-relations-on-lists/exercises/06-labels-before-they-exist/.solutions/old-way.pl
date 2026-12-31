:- module(a03_labels_before_they_exist, [assemble/2]).

% The old way: the first pass collects the labels in a table, and the second one uses it.
assemble(Program, Code) :- table(Program, 0, Table), emit(Program, Table, Code).

table([], _, []).
table([Label-_|Lines], Address, Table) :-
    ( Label == none -> Table = More ; Table = [Label-Address|More] ),
    Next is Address + 1,
    table(Lines, Next, More).

emit([], _, []).
emit([_-Instruction|Lines], Table, [Coded|Code]) :-
    coded(Instruction, Table, Coded),
    emit(Lines, Table, Code).

coded(nop, _, nop).
coded(add(N), _, add(N)).
coded(jump(Label), Table, jump(Address)) :- member(Label-Address, Table).
coded(jump_if_zero(Label), Table, jump_if_zero(Address)) :- member(Label-Address, Table).
