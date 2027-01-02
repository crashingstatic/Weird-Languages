-module(a_loop_that_remembers).
-export([start/0, add/2, undo/1, value/1]).

%% A new counter, at 0.
start() -> spawn(fun() -> loop(0, []) end).

%% These two send a message, and don't wait for anything.
add(Counter, N) -> Counter ! {add, N}, ok.
undo(Counter) -> Counter ! undo, ok.

%% This one waits for the answer. self() is the pid of whoever asks.
value(Counter) -> Counter ! {value, self()}, receive {value, N} -> N end.

%% What the counter does, for as long as it lives. Whatever it knows is in its arguments: the number, and
%% the numbers before that, newest first.
loop(Now, Before) ->
    receive
        {add, N} -> loop(Now + N, [Now | Before]);
        undo when Before =/= [] -> loop(hd(Before), tl(Before));
        undo -> loop(Now, Before);
        {value, Asker} -> Asker ! {value, Now}, loop(Now, Before)
    end.
