:- module(a08_dead_code, [live/2, dead/2]).

% Circles in the call graph would keep `live` going forever.
:- table live/2.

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
live(App, F) :- live(App, G), calls(App, G, F).

% dead(+App, ?F): first a known F, and then the question. The table for `live` is finished before
% `\+` looks at it.
dead(App, F) :- function(App, F), \+ live(App, F).
