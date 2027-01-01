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

% Is the next machine open? That depends on everything the intruder controls by then, so it can't be
% a fact about two machines.

% takeover(?Start, ?Target): someone who controls Start can end up in control of Target.
% `connected` goes first. It fills in Near, so the question that follows is a smaller one.
takeover(Start, Target) :-
    connected(Near, Target), controls(Start, Near), opens(Start, Target).

% controls(?Start, ?Machine): Start itself, or a machine taken over from there.
controls(Machine, Machine).
controls(Start, Machine) :- takeover(Start, Machine).

% opens(?Start, +Machine): a flaw opens it for anyone, and a password for those who found it.
opens(_, Machine) :- runs(Machine, Program), flawed(Program).
opens(Start, Machine) :- password_on(Other, Machine), controls(Start, Other).
