-module(skip_the_comments).
-export([strip/1]).

%% Outside of a comment. Replace each ?___.
strip("/*" ++ Rest) -> ?___;
strip([Char | Rest]) -> ?___;
strip([]) -> [].

%% Inside of a comment.
comment(?___) -> ?___;
comment([_ | Rest]) -> ?___.
