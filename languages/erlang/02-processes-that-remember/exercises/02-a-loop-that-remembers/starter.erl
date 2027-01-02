-module(a_loop_that_remembers).
-export([start/0, add/2, undo/1, value/1]).

%% A new counter, at 0. Replace each ?___.
start() -> spawn(fun() -> loop(?___) end).

%% These two send a message, and don't wait for anything.
add(Counter, N) -> Counter ! {add, N}, ok.
undo(Counter) -> Counter ! undo, ok.

%% This one waits for the answer. self() is the pid of whoever asks.
value(Counter) -> Counter ! {value, self()}, receive {value, N} -> N end.

%% What the counter does, for as long as it lives. loop may have as many arguments as you like.
loop(?___) ->
    receive
        {add, N} -> ?___;
        undo -> ?___;
        {value, Asker} -> Asker ! {value, ?___}, ?___
    end.
