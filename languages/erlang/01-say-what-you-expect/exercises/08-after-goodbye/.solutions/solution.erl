-module(after_goodbye).
-export([said/1]).

%% What was said during a visit: [{Name, Room, Text}], oldest first.
said(Events) -> said(Events, new).

said([{say, Text} | Rest], {room, Name, Room}) -> [{Name, Room, Text} | said(Rest, {room, Name, Room})];
said([Event | Rest], State) -> said(Rest, next(State, Event));
said([], _) -> [].

%% Each line is an arrow in the drawing of the states. Whatever isn't here can't happen.
next(new, {hello, Name}) -> {lobby, Name};
next({lobby, Name}, {join, Room}) -> {room, Name, Room};
next({room, Name, _}, leave) -> {lobby, Name};
next({lobby, _}, bye) -> closed;
next({room, _, _}, bye) -> closed.
