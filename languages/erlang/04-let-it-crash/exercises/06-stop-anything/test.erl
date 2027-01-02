-module(test).
-export([questions/0]).
-import(stop_anything, [run/2]).
-import(lab, [gone/1]).

questions() -> [
    {"It's done in time", fun() -> run(fun() -> 6 * 7 end, 3000) end, {ok, 42}},
    {"It crashes", fun() -> run(fun() -> list_to_integer("many") end, 3000) end, {crashed, badarg}},
    {"It counts, and there's no last number", fun() -> run(fun() -> count(0) end, 50) end, too_long},
    {"It counts, and there's no last number. Does it still count afterward?",
     fun() ->
         Me = self(),
         too_long = run(fun() -> Me ! {counter, self()}, count(0) end, 1000),
         is_process_alive(receive {counter, Pid} -> Pid end)
     end, false},
    {"It waits for something that never comes. Does it still wait afterward?",
     fun() ->
         Me = self(),
         too_long = run(fun() -> Me ! {waiter, self()}, receive this_never_comes -> ok end end, 1000),
         is_process_alive(receive {waiter, Pid} -> Pid end)
     end, false},
    {"It doesn't want to stop. Is it still there afterward?",
     fun() ->
         Me = self(),
         too_long = run(fun() -> Me ! {stubborn, self()}, never_give_up() end, 1000),
         gone(receive {stubborn, Pid} -> Pid end)
     end, true},
    {"It had no time at all. What's in your mailbox afterward?",
     fun() ->
         _ = run(fun() -> 42 end, 0),
         receive Message -> Message after 300 -> nothing end
     end, nothing}
].

count(N) -> count(N + 1).

%% Exit signals are only messages to it, and it ignores those.
never_give_up() -> process_flag(trap_exit, true), ignore_everything().
ignore_everything() -> receive _ -> ignore_everything() end.
