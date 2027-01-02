-module(test).
-export([questions/0]).
-import(cause_of_death, [fate/2]).
-import(lab, [gone/1, wait_until/1]).

questions() -> [
    {"It had nothing more to do",
     fun() -> Pid = once_watched(fun() -> bye end), fate(Pid, 3000) end, done},
    {"Somebody kills it",
     fun() -> Pid = once_watched(fun() -> exit(self(), kill) end), fate(Pid, 3000) end, killed},
    {"It ended long ago",
     fun() -> Pid = spawn(fun() -> bye end), true = gone(Pid), fate(Pid, 3000) end, already_gone},
    {"It wants a number, and gets a word",
     fun() ->
         Pid = once_watched(fun() -> list_to_integer("many") end),
         fate(Pid, 3000)
     end, {crashed, badarg}},
    {"It claims that a file exists, and it doesn't",
     fun() ->
         Pid = once_watched(fun() -> {ok, _} = file:read_file("no/such/file") end),
         fate(Pid, 3000)
     end, {crashed, {badmatch, {error, enoent}}}},
    {"It's still waiting for something", fun() -> fate(spawn(fun forever/0), 50) end, at_work},
    {"You've waited long enough, and said at_work. Later, it ends. Do you get a message?",
     fun() ->
         Pid = spawn(fun forever/0),
         at_work = fate(Pid, 50),
         exit(Pid, kill),
         receive Message -> Message after 500 -> nothing end
     end, nothing}
].

forever() -> receive this_never_comes -> ok end.

%% Starts a process that does nothing before somebody watches it.
once_watched(Fun) ->
    spawn(fun() ->
        wait_until(fun() -> process_info(self(), monitored_by) =/= {monitored_by, []} end),
        Fun()
    end).
