-module(same_bug).
-export([bug/1, groups/1]).

%% The same term for the same bug: what kind of crash it was, and the place in our own program.
bug({Reason, Stack}) -> {kind(Reason), place(Stack)}.

%% A reason is often {Kind, Value}. The value is what happened to be there this time.
kind(Reason) when is_atom(Reason) -> Reason;
kind(Reason) when tuple_size(Reason) > 0 -> kind(element(1, Reason));
kind(_) -> other.

%% The innermost call that's ours. What we call in Erlang's library works, unless we give it nonsense.
%% And who called us doesn't matter.
place(Stack) ->
    case [Call || {Module, _, _, _} = Call <- Stack, not from_erlang(Module)] of
        [{Module, Function, _, Where} | _] -> {Module, Function, proplists:get_value(line, Where)};
        [] -> nowhere
    end.

from_erlang(Module) ->
    case code:which(Module) of
        preloaded -> true;
        File when is_list(File) -> lists:prefix(code:lib_dir(), File);
        _ -> false
    end.

%% Lists of reports with the same bug, the longest first.
groups(Reports) ->
    Groups = maps:values(maps:groups_from_list(fun bug/1, Reports)),
    lists:sort(fun(A, B) -> length(A) >= length(B) end, Groups).
