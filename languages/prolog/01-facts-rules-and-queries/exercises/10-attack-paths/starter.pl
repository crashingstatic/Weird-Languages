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

% TASK: write takeover(Start, Target). You may want other predicates to help.
