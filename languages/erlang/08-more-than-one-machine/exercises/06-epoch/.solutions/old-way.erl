-module(epoch).
-export([office/0, become_boss/1, store/0, write/3, read/1]).

%% Every permit is unique, and nobody can guess it.
office() -> no_state_needed.

become_boss(Office) -> {make_ref(), Office}.

%% The boss whose permit the store knows, all bosses before it, and the value.
store() -> {nobody, [], none}.

%% A permit that the store hasn't seen yet comes from a new boss. The one before it has lost the job.
write(Boss, Value, {Boss, Former, _}) -> {ok, {Boss, Former, Value}};
write(Permit, Value, {Boss, Former, Old}) ->
    case lists:member(Permit, Former) of
        true -> {not_boss, {Boss, Former, Old}};
        false -> {ok, {Permit, [Boss | Former], Value}}
    end.

read({_, _, Value}) -> Value.
