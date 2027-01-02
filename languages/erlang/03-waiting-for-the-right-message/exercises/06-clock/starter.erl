-module(clock).
-export([start/0, now/1, remind/3, cancel/2, pass/2]).

%% A new clock, which shows 0.
start() -> ?___.

%% What the clock shows, in milliseconds.
now(_Clock) -> ?___.

%% In Ms milliseconds, whoever called this gets Message. Returns a reference for cancel.
remind(_Clock, _Ms, _Message) -> ?___.

%% This reminder isn't wanted any more.
cancel(_Clock, _Reference) -> ?___.

%% Lets Ms milliseconds pass. Afterward, everybody whose time has come has been sent their message.
pass(_Clock, _Ms) -> ?___.
