:- module(programs, []).
% The network from 01/10, and a small shop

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

step(A, B) :- connected(A, B), runs(B, Program), flawed(Program).
step(A, B) :- connected(A, B), password_on(A, B).

takeover(A, B) :- step(A, B).
takeover(A, C) :- step(A, B), takeover(B, C).

price(tea, 3).
price(cake, 5).

bargain(Item) :- price(Item, Price), Price < 4.
