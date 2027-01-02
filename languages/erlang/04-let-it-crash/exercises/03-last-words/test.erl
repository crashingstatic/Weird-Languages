-module(test).
-export([questions/0]).
-import(last_words, [run/1]).
-import(lab, [received/2]).

questions() -> [
    {"What's 6 * 7?", fun() -> run(fun() -> 6 * 7 end) end, {ok, 42}},
    {"Does it really run in another process?",
     fun() -> {ok, Pid} = run(fun() -> self() end), Pid =:= self() end, false},
    {"It crashes, and you don't",
     fun() -> run(fun() -> list_to_integer("many") end) end, {crashed, badarg}},
    {"It gives up by itself", fun() -> run(fun() -> exit(bored) end) end, {crashed, bored}},
    {"Somebody kills it", fun() -> run(fun() -> exit(self(), kill) end) end, {crashed, killed}},
    {"It returns `normal`, and nothing was wrong", fun() -> run(fun() -> normal end) end, {ok, normal}},
    {"It returns a list of complaints, and nothing was wrong",
     fun() -> run(fun() -> {badarg, [no_sugar, no_milk]} end) end, {ok, {badarg, [no_sugar, no_milk]}}},
    {"How many messages did you get?",
     fun() -> messages_to(fun() -> {ok, 42} = run(fun() -> 6 * 7 end) end) end, 1}
].

%% Runs Fun in a process, and counts the messages that this one gets. The first one is ours.
messages_to(Fun) ->
    {Pid, Ref} = spawn_monitor(fun() -> receive go -> Fun() end end),
    Count = received(Pid, fun() -> Pid ! go, receive {'DOWN', Ref, _, _, normal} -> ok end end),
    Count - 1.
