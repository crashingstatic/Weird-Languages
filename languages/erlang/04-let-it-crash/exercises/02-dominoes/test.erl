-module(test).
-export([questions/0]).
-import(dominoes, [pairs/1, done/0]).
-import(lab, [at_once/1]).

questions() -> [
    {"Nobody to link", fun() -> pairs([one]) end, []},
    {"Ten processes. How many links does it take?", fun() -> length(pairs(lists:seq(1, 10))) end, 9},
    {"Number 1 crashes. How many of the ten are left?",
     fun() -> left_after(1, fun() -> exit(no_flour) end) end, 0},
    {"Ten cakes, and a crash at each place. How many are left of each ten?",
     fun() ->
         at_once([fun() -> left_after(N, fun() -> exit(no_flour) end) end || N <- lists:seq(1, 10)])
     end, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]},
    {"Number 5 has nothing more to do, and ends. How many are left?",
     fun() -> left_after(5, fun() -> bye end) end, 9},
    {"Number 5 says that the cake is done. How many are left?",
     fun() -> left_after(5, fun() -> done() end) end, 0}
].

%% Starts ten processes, links the pairs, and lets number N do something. How many are there afterward?
%% They all have a second to go.
left_after(N, Does) ->
    Pids = [spawn(fun baker/0) || _ <- lists:seq(1, 10)],
    [link_them(A, B) || {A, B} <- pairs(Pids)],
    lists:nth(N, Pids) ! {do, Does},
    still_there(Pids, erlang:monotonic_time(millisecond) + 1000).

baker() ->
    receive
        {link, To, From} -> link(To), From ! linked, baker();
        {do, Does} -> Does()
    end.

link_them(A, B) -> A ! {link, B, self()}, receive linked -> ok end.

still_there(Pids, End) ->
    Alive = length([Pid || Pid <- Pids, is_process_alive(Pid)]),
    case Alive > 0 andalso erlang:monotonic_time(millisecond) < End of
        true -> timer:sleep(5), still_there(Pids, End);
        false -> Alive
    end.
