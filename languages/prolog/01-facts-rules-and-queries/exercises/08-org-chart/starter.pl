:- module(a01_org_chart, [manages/2, over/2, peers/2, skips/2, shared_boss/3]).

:- dynamic manages/2.

% TASK: write the facts for manages/2, and rules for
%   over(Boss, Person)          at any distance
%   peers(A, B)                 different people, same manager
%   skips(A, B)                 A manages B's manager
%   shared_boss(A, B, Boss)     Boss is above two different people
