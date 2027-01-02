-module(dominoes).
-export([pairs/1, done/0]).

%% The pairs that must be linked, so that all of them go if one crashes. Replace each ?___.
pairs([First, Second | Rest]) -> [?___ | pairs(?___)];
pairs(_) -> [].

%% One of them calls this when the cake is done. Afterward, nobody is left.
done() -> ?___.
