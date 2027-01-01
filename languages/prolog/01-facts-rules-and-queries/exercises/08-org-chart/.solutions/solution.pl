:- module(a01_org_chart, [manages/2, over/2, peers/2, same_level/2, shared_boss/3]).

:- dynamic manages/2.

% The only data. Everything else follows from it.
manages(dana, kim).
manages(dana, lee).
manages(kim, max).
manages(kim, nora).
manages(lee, omar).
manages(max, pia).

over(Boss, Person) :- manages(Boss, Person).
over(Boss, Person) :- manages(Manager, Person), over(Boss, Manager).

peers(A, B) :- dif(A, B), manages(Manager, A), manages(Manager, B).

% `over` climbs on one side. This one climbs on both sides at once, until two people have the same
% manager. It never counts a level.
same_level(A, B) :- peers(A, B).
same_level(A, B) :- manages(BossA, A), same_level(BossA, BossB), manages(BossB, B).

shared_boss(A, B, Boss) :- dif(A, B), over(Boss, A), over(Boss, B).
