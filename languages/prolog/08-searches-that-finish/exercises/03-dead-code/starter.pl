:- module(a08_dead_code, [live/2, dead/2]).

% TASK: one line is missing here.
:- table ___.

entry(shop, main).
entry(editor, start).

% calls(App, F, G): F calls G.
calls(shop, main, show).
calls(shop, main, pay).
calls(shop, show, draw).
calls(shop, draw, show).
calls(shop, parse_old, log_old).
calls(shop, log_old, parse_old).
calls(shop, log_old, draw).
calls(shop, refund, pay).
calls(editor, start, start).

function(App, F) :- entry(App, F).
function(App, F) :- calls(App, F, _).
function(App, F) :- calls(App, _, F).

% live(+App, ?F)
live(App, F) :- entry(App, F).
live(App, F) :- ___.

% dead(+App, ?F)
dead(App, F) :- ___.
