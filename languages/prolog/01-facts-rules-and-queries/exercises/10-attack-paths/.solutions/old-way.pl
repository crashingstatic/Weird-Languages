:- module(a01_attack_paths, [takeover/2, flawed/1]).

:- dynamic flawed/1.

connected(printer, mail).
connected(laptop, mail).
connected(laptop, web).
connected(mail, files).
connected(web, database).
connected(files, payroll).
connected(database, payroll).

runs(mail, oldmail).
runs(web, webserver).
runs(database, sql).
runs(files, fileshare).
runs(payroll, payday).

flawed(oldmail).
flawed(fileshare).

password_on(laptop, web).
password_on(files, payroll).
password_on(mail, database).

% The old way: start with one machine, and add others until nothing new comes out.
takeover(Start, Target) :-
    saturate([Start], Machines), member(Target, Machines), Target \== Start.

saturate(Known, Machines) :- new_machine(Known, New), !, saturate([New|Known], Machines).
saturate(Machines, Machines).

new_machine(Known, New) :-
    member(Near, Known), connected(Near, New), \+ member(New, Known), opens(Known, New).

opens(_, Machine) :- runs(Machine, Program), flawed(Program).
opens(Known, Machine) :- password_on(Other, Machine), member(Other, Known).
