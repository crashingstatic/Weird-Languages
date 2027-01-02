-module(skip_the_comments).
-export([strip/1]).

%% Outside of a comment.
strip("/*" ++ Rest) -> comment(Rest);
strip([Char | Rest]) -> [Char | strip(Rest)];
strip([]) -> [].

%% Inside of a comment. Nothing is kept until it's over.
comment("*/" ++ Rest) -> strip(Rest);
comment([_ | Rest]) -> comment(Rest).
