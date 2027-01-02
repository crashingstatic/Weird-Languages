-module(test).
-export([questions/0]).
-import(everyone_goes, [all/2]).
-import(lab, [gate/0, open/1, wait/1, within/2]).

questions() -> [
    {"Three numbers, doubled", fun() -> all(fun(N) -> N * 2 end, [1, 2, 3]) end, {ok, [2, 4, 6]}},
    {"The first one waits for the last one",
     fun() ->
         Gate = gate(),
         Work = fun(first) -> wait(Gate), slow; (last) -> open(Gate), quick end,
         within(2000, fun() -> all(Work, [first, last]) end)
     end, {ok, [slow, quick]}},
    {"Nothing to do", fun() -> all(fun(N) -> N * 2 end, []) end, {ok, []}},
    {"The first one never ends, and the second one finds no flight",
     fun() ->
         Work = fun(hotel) -> forever(); (flight) -> error(no_flight) end,
         within(2000, fun() -> all(Work, [hotel, flight]) end)
     end, {failed, no_flight}},
    {"There's no flight. How many of the other nine are still at work?",
     fun() ->
         Others = nobody_yet(),
         Work = fun(flight) -> all_there(Others), error(no_flight); (_) -> works(Others) end,
         {failed, no_flight} = all(Work, [1, 2, 3, 4, flight, 5, 6, 7, 8, 9]),
         still_there(all_there(Others))
     end, 0},
    {"The customer is killed. How many of the nine are still at work?",
     fun() ->
         Others = nobody_yet(),
         Customer = spawn(fun() -> all(fun(_) -> works(Others) end, [1, 2, 3, 4, 5, 6, 7, 8, 9]) end),
         _ = all_there(Others),
         exit(Customer, kill),
         still_there(all_there(Others))
     end, 0},
    {"Is the customer's own helper still there after a crash? And the letter?",
     fun() ->
         Helper = spawn_link(fun forever/0),
         self() ! {letter, from_home},
         {failed, no_flight} = all(fun(_) -> error(no_flight) end, [1, 2, 3]),
         {is_process_alive(Helper), all_my_mail()}
     end, {true, [{letter, from_home}]}}
].

forever() -> receive this_never_comes -> ok end.

all_my_mail() -> receive Message -> [Message | all_my_mail()] after 200 -> [] end.

%% Keeps the pids of nine processes that say they're at work. all_there(Others) returns when it has all nine.
nobody_yet() ->
    spawn(fun() ->
        Pids = [receive {at_work, Pid} -> Pid end || _ <- lists:seq(1, 9)],
        tell_everyone(Pids)
    end).
tell_everyone(Pids) -> receive {who, From} -> From ! {these, Pids}, tell_everyone(Pids) end.

works(Others) -> Others ! {at_work, self()}, forever().
all_there(Others) -> Others ! {who, self()}, receive {these, Pids} -> Pids end.

%% How many of them are there? They get a second to go.
still_there(Pids) -> still_there(Pids, erlang:monotonic_time(millisecond) + 1000).
still_there(Pids, End) ->
    Alive = length([Pid || Pid <- Pids, is_process_alive(Pid)]),
    case Alive > 0 andalso erlang:monotonic_time(millisecond) < End of
        true -> timer:sleep(5), still_there(Pids, End);
        false -> Alive
    end.
