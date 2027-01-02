-module(test).
-export([questions/0]).
-import(cage, [run/2]).
-import(lab, [gone/1]).

questions() -> [
    {"It does its work",
     fun() -> run(fun() -> 6 * 7 end, #{time => 3000, memory => 50_000_000}) end, {ok, 42}},
    {"It crashes. Why, and where?",
     fun() ->
         Crashes = fun() -> list_to_integer("many") end,
         {crashed, {Reason, Stack}} = run(Crashes, #{time => 3000, memory => 50_000_000}),
         {Reason, [Function || {erlang, Function, _, _} <- Stack]}
     end, {badarg, [list_to_integer]}},
    {"It gives up by itself",
     fun() ->
         {crashed, {Reason, _}} = run(fun() -> exit(bored) end, #{time => 3000, memory => 50_000_000}),
         Reason
     end, bored},
    {"It never ends", fun() -> run(fun forever/0, #{time => 50, memory => 50_000_000}) end, too_long},
    {"It needs 30 MB for a list, and may have 10",
     fun() -> run(fun() -> length(lists:seq(1, 2_000_000)) end, #{time => 3000, memory => 10_000_000}) end,
     too_big},
    {"It needs 8 MB, and may have 100",
     fun() -> run(fun() -> length(lists:seq(1, 500_000)) end, #{time => 3000, memory => 100_000_000}) end,
     {ok, 500_000}},
    {"It reads 50 files of a megabyte each, and may have 10",
     fun() ->
         ReadsFiles = fun() -> length([a_megabyte() || _ <- lists:seq(1, 50)]) end,
         run(ReadsFiles, #{time => 3000, memory => 10_000_000})
     end, too_big},
    {"It prints something",
     fun() -> run(fun() -> io:format("") end, #{time => 3000, memory => 50_000_000}) end, {ok, ok}},
    {"It ignores exit signals, and never ends. Is it gone?",
     fun() ->
         Me = self(),
         Stubborn = fun() -> process_flag(trap_exit, true), Me ! {it_is, self()}, forever() end,
         Outcome = run(Stubborn, #{time => 1000, memory => 50_000_000}),
         {Outcome, gone(receive {it_is, Pid} -> Pid end)}
     end, {too_long, true}},
    {"It's done, but it has started another process. Is that gone?",
     fun() ->
         {ok, Child} = run(fun() -> spawn(fun forever/0) end, #{time => 3000, memory => 50_000_000}),
         gone(Child)
     end, true},
    {"Its child has started a child, and ended. Is the grandchild gone?",
     fun() ->
         {ok, Grandchild} = run(fun has_a_grandchild/0, #{time => 3000, memory => 50_000_000}),
         gone(Grandchild)
     end, true},
    {"Meanwhile, somebody else has started a process. Is that one still there?",
     fun() ->
         Other = somebody_else(),
         Asks = fun() -> Other ! {start_one, self()}, receive {started, Pid} -> Pid end end,
         {ok, Theirs} = run(Asks, #{time => 3000, memory => 50_000_000}),
         is_process_alive(Theirs)
     end, true},
    {"Whoever wanted the answer is killed. Is everything else gone, too?",
     fun() ->
         Me = self(),
         Works = fun() -> Me ! {it_is, self(), spawn(fun forever/0)}, forever() end,
         Caller = spawn(fun() -> run(Works, #{time => 60_000, memory => 50_000_000}) end),
         {Pid, Child} = receive {it_is, P, C} -> {P, C} end,
         exit(Caller, kill),
         [{it, gone(Pid)}, {its_child, gone(Child)}]
     end, [{it, true}, {its_child, true}]},
    {"Is there any mail left after all this?",
     fun() ->
         too_long = run(fun forever/0, #{time => 50, memory => 50_000_000}),
         {ok, 42} = run(fun() -> 42 end, #{time => 3000, memory => 50_000_000}),
         receive Anything -> Anything after 200 -> nothing end
     end, nothing}
].

forever() -> receive this_never_comes -> ok end.

a_megabyte() -> binary:copy(<<"x">>, 1_000_000).

%% Returns once the grandchild is there, and the child isn't.
has_a_grandchild() ->
    Me = self(),
    {_, Ref} = spawn_monitor(fun() -> Me ! {grandchild, spawn(fun forever/0)} end),
    receive {'DOWN', Ref, _, _, _} -> ok end,
    receive {grandchild, Pid} -> Pid end.

%% A process that starts another one when it's asked to.
somebody_else() ->
    spawn(fun() ->
        receive {start_one, From} -> From ! {started, spawn(fun forever/0)} end,
        forever()
    end).
