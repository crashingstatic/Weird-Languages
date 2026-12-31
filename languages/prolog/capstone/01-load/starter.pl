:- module(capstone_load, [load/2]).
:- use_module(exercise(03/04)).
:- use_module(exercise(05/03), [number//1]).
:- use_module(exercise(05/09)).
:- use_module(exercise(05/10)).

:- portray_text(true), set_portray_text(min_length, 1).

% load(+Text, -Result): Text is a list of codes. Result is ok(protocol(Steps, Claims, Settings)),
% mistake(Line) or unknown(Name).
%
% TASK: write load(Text, Result).
