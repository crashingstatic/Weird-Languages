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

% One step. Two reasons, so two rules.
step(A, B) :- connected(A, B), runs(B, Program), flawed(Program).
step(A, B) :- connected(A, B), password_on(A, B).

% Any number of steps. Nothing here says where the search starts.
takeover(A, B) :- step(A, B).
takeover(A, C) :- step(A, B), takeover(B, C).
