:- module(a01_org_chart, [manages/2, over/2, peers/2, same_level/2, shared_boss/3]).

:- dynamic manages/2.

% TASK: write the facts for manages/2, and rules for
%   over(Boss, Person)          at any distance
%   peers(A, B)                 different people, same manager
%   same_level(A, B)            different people, equally many levels below Dana
%   shared_boss(A, B, Boss)     Boss is above two different people
