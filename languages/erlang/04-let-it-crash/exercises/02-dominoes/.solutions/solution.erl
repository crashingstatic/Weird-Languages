-module(dominoes).
-export([pairs/1, done/0]).

%% The pairs that must be linked, so that all of them go if one crashes. It's a chain: whoever is hit
%% passes the signal on.
pairs([First, Second | Rest]) -> [{First, Second} | pairs([Second | Rest])];
pairs(_) -> [].

%% One of them calls this when the cake is done. Any reason will do, except for `normal`.
done() -> exit(cake_is_done).
