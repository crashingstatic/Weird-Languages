-module(epoch).
-export([office/0, become_boss/1, store/0, write/3, read/1]).

%% An office that hasn't given out any permits.
office() -> ?___.

%% From now on, somebody else is the boss. Returns {Permit, Office}.
become_boss(Office) -> ?___.

%% A store in which nothing was written.
store() -> ?___.

%% Returns {ok, Store}, or {not_boss, Store} if the store has accepted something from a later boss.
write(Permit, Value, Store) -> ?___.

%% What was written last, or none.
read(Store) -> ?___.
