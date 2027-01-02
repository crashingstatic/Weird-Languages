-module(after_goodbye).
-export([said/1]).

%% What was said during a visit: [{Name, Room, Text}], oldest first.
%% How will you remember what has happened so far?
