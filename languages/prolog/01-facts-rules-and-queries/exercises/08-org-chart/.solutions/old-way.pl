:- module(a01_org_chart, [manages/2, over/2, peers/2, same_level/2, shared_boss/3]).

:- dynamic manages/2.

manages(dana, kim).
manages(dana, lee).
manages(kim, max).
manages(kim, nora).
manages(lee, omar).
manages(max, pia).

% The old way: work out who is above whom once, and store it, so that lookups are fast.
over(dana, kim).
over(dana, lee).
over(dana, max).
over(dana, nora).
over(dana, omar).
over(dana, pia).
over(kim, max).
over(kim, nora).
over(kim, pia).
over(lee, omar).
over(max, pia).

peers(A, B) :- dif(A, B), manages(Manager, A), manages(Manager, B).

same_level(A, B) :- peers(A, B).
same_level(A, B) :- manages(BossA, A), same_level(BossA, BossB), manages(BossB, B).

shared_boss(A, B, Boss) :- dif(A, B), over(Boss, A), over(Boss, B).
