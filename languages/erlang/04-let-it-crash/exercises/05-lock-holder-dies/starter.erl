-module(lock_holder_dies).
-export([new/0, with/2]).

%% A new lock, which nobody holds.
new() -> ?___.

%% Waits until this process gets the lock, runs Fun, and returns what it returned.
with(_Lock, _Fun) -> ?___.
