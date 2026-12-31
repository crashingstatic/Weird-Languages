:- module(a04_shortest_program, [run/3, shortest_program/3]).
:- use_module(exercise(04/08)).

% The old way: an interpreter, and a table of the tricks that we know.
step(xor(X, Y), Regs0, Regs) :-
    two(X, Y, Regs0, Old, V), New is Old xor V, change(X, New, Regs0, Regs).
step(add(X, Y), Regs0, Regs) :-
    two(X, Y, Regs0, Old, V), New is Old + V, change(X, New, Regs0, Regs).
step(sub(X, Y), Regs0, Regs) :-
    two(X, Y, Regs0, Old, V), New is Old - V, change(X, New, Regs0, Regs).
step(neg(X), Regs0, Regs) :- value(X, Regs0, Old), New is -Old, change(X, New, Regs0, Regs).

two(X, Y, Regs, VX, VY) :- value(X, Regs, VX), value(Y, Regs, VY).

value(a, regs(A, _), A).
value(b, regs(_, B), B).

change(a, New, regs(_, B), regs(New, B)).
change(b, New, regs(A, _), regs(A, New)).

run([], Regs, Regs).
run([Instruction|Program], Regs0, Regs) :-
    step(Instruction, Regs0, Regs1), run(Program, Regs1, Regs).

trick([xor], [xor(a, b), xor(b, a), xor(a, b)]).    % swap two registers
trick([xor], [xor(a, a)]).                          % set a register to zero

shortest_program(Names, Examples, Program) :- trick(Names, Program), works(Examples, Program).

works([], _).
works([Before-After|Examples], Program) :- run(Program, Before, After), works(Examples, Program).
