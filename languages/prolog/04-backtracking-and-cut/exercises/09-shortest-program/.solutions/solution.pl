:- module(a04_shortest_program, [run/3, shortest_program/3]).
:- use_module(exercise(04/08)).

% step(?Instruction, +Regs0, ?Regs): an unknown instruction gets filled in, one after the other.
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

% run(?Program, +Regs0, ?Regs)
run([], Regs, Regs).
run([Instruction|Program], Regs0, Regs) :-
    step(Instruction, Regs0, Regs1), run(Program, Regs1, Regs).

% shortest_program(+Names, +Examples, -Program)
shortest_program(Names, Examples, Program) :-
    shortest(Program, ( allowed(Program, Names), works(Examples, Program) )).

allowed([], _).
allowed([Instruction|Program], Names) :-
    member(Name, Names), named(Instruction, Name), allowed(Program, Names).

named(xor(_, _), xor).
named(add(_, _), add).
named(sub(_, _), sub).
named(neg(_), neg).

% The first example fills in the program. The others can only agree, or send us back.
works([], _).
works([Before-After|Examples], Program) :- run(Program, Before, After), works(Examples, Program).
