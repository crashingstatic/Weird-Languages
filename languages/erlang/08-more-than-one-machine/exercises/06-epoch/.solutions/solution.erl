-module(epoch).
-export([office/0, become_boss/1, store/0, write/3, read/1]).

%% An office only counts.
office() -> 0.

%% Every permit is higher than all before it.
become_boss(Last) -> {Last + 1, Last + 1}.

%% The highest permit that the store has seen, and the value.
store() -> {0, none}.

%% Returns {ok, Store}, or {not_boss, Store} if the store has accepted something from a later boss.
write(Permit, _, {Highest, _} = Store) when Permit < Highest -> {not_boss, Store};
write(Permit, Value, _) -> {ok, {Permit, Value}}.

read({_, Value}) -> Value.
