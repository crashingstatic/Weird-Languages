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

step(A, B) :- connected(A, B), runs(B, Program), flawed(Program).
step(A, B) :- connected(A, B), password_on(A, B).

% The old way: a breadth-first search from Start, with a queue and a list of visited machines.
takeover(Start, Target) :-
    search([Start], [Start], Found), member(Target, Found), Target \== Start.

search([], Visited, Visited).
search([Machine|Queue], Visited, Found) :-
    findall(Next, ( step(Machine, Next), \+ member(Next, Visited) ), New0), sort(New0, New),
    append(Queue, New, Queue1), append(Visited, New, Visited1),
    search(Queue1, Visited1, Found).
