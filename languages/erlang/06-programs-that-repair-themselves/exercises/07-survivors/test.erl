-module(test).
-export([questions/0]).
-import(survivors, [start/2, add/2, total/1]).
-import(lab, [rush/2, gate/0, open/1, wait/1, within/2, calm/0]).

%% In these tests, a donation is the amount itself, or something worse.
questions() -> [
    {"Two donations",
     fun() -> C = start(fun connect/0, fun ask/2), {add(C, 5), add(C, 7), total(C)} end,
     {{ok, 5}, {ok, 12}, 12}},
    {"The bank's library crashes at the third one",
     fun() ->
         C = start(fun connect/0, fun ask/2), add(C, 5), add(C, 7),
         {add(C, crash), total(C), add(C, 1)}
     end, {crashed, 12, {ok, 13}}},
    {"At the third one, it takes the whole process with it",
     fun() ->
         C = start(fun connect/0, fun ask/2), add(C, 5), add(C, 7),
         {add(C, kill), total(C), add(C, 1)}
     end, {crashed, 12, {ok, 13}}},
    {"It's killed between two donations",
     fun() ->
         C = start(fun connect/0, fun ask/2),
         Me = self(),
         add(C, 5), add(C, {whoever_asks, fun(Pid) -> Me ! {asks, Pid}, 7 end}),
         receive {asks, Pid} -> exit(Pid, kill) end, calm(),
         {total(C), add(C, 1)}
     end, {12, {ok, 13}}},
    {"It's killed while it asks the bank, 100 times. Each time, there's a donation of 1 before",
     fun() ->
         C = start(fun connect/0, fun ask/2),
         [{add(C, 1), add(C, kill)} || _ <- lists:seq(1, 100)],
         total(C)
     end, 100},
    {"The bank takes its time. Can we see the total meanwhile, and does the donation count afterward?",
     fun() ->
         C = start(fun connect/0, fun ask/2),
         Bank = gate(),
         add(C, 5),
         spawn_monitor(fun() -> exit(add(C, {wait, Bank, 7})) end), calm(),
         Meanwhile = within(1000, fun() -> total(C) end),
         open(Bank),
         receive {'DOWN', _, _, _, Answer} -> {Meanwhile, Answer} end
     end, {5, {ok, 12}}},
    {"Ten donations, and then it's killed, and ten more. How often did we connect to the bank?",
     fun() ->
         Connections = counters:new(1, []),
         C = start(fun() -> counters:add(Connections, 1, 1), connect() end, fun ask/2),
         [add(C, 1) || _ <- lists:seq(1, 10)], add(C, kill), [add(C, 1) || _ <- lists:seq(1, 10)],
         counters:get(Connections, 1)
     end, 2},
    {"Ten people donate at the same time. Nine give 1, and the other one kills it. How many get an answer, "
     "and is the total what they were told?",
     fun() ->
         C = start(fun connect/0, fun ask/2),
         Answers = rush(C, [fun() -> add(C, Donation) end || Donation <- [1, 1, 1, 1, kill, 1, 1, 1, 1, 1]]),
         {length(Answers), total(C) =:= length([ok || {ok, _} <- Answers])}
     end, {10, true}}
].

connect() -> a_connection.

ask(a_connection, crash) -> error(out_of_memory);
ask(a_connection, kill) -> exit(self(), kill), receive never -> ok end;
ask(a_connection, {wait, Gate, Amount}) -> wait(Gate), Amount;
ask(a_connection, {whoever_asks, Fun}) -> Fun(self());
ask(a_connection, Amount) -> Amount.
