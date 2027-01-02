-module(same_bug).
-export([bug/1, groups/1]).

%% The same message means the same bug.
bug({Reason, _Stack}) -> Reason.

groups(Reports) ->
    Groups = maps:values(maps:groups_from_list(fun bug/1, Reports)),
    lists:sort(fun(A, B) -> length(A) >= length(B) end, Groups).
