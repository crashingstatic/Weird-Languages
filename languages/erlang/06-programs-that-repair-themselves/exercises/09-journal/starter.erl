-module(journal).
-export([open/1, write/2, close/1]).

%% {Entries, Journal}: all entries in this file, the oldest first. If there's no such file, it's created.

%% Adds an entry, and returns ok once it's on the disk.

%% ok.
