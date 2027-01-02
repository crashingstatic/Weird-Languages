-module(test).
-export([questions/0]).
-import(death_notice, [start/2, ask/2]).
-import(lab, [frozen/2, within/2, wait_until/1, gone/1, calm/0]).

questions() -> [
    {"Two questions", fun() -> S = start(0, fun up/2), {ask(S, up), ask(S, up)} end, {{ok, 1}, {ok, 2}}},
    {"This one takes a while",
     fun() -> S = start(0, fun(think, N) -> timer:sleep(1000), {done, N} end), ask(S, think) end, {ok, done}},
    {"The server dies while you wait",
     fun() ->
         S = start(0, fun(_, _) -> exit(power_cut) end),
         Caller = frozen(S, fun() -> someone(fun() -> ask(S, up) end) end),
         within(1000, fun() -> got(Caller) end)
     end, {died, power_cut}},
    {"Somebody kills it while it thinks",
     fun() ->
         S = start(0, fun(_, _) -> think_forever() end),
         Caller = someone(fun() -> ask(S, up) end),
         exit(S, kill),
         within(1000, fun() -> got(Caller) end)
     end, {died, killed}},
    {"It was dead before you asked",
     fun() ->
         S = start(0, fun up/2), exit(S, kill), gone(S),
         within(1000, fun() -> ask(S, up) end)
     end, {died, noproc}},
    {"Ten wait, and the first question kills it",
     fun() ->
         S = start(0, fun(_, _) -> exit(power_cut) end),
         Callers = frozen(S, fun() -> [someone(fun() -> ask(S, up) end) || _ <- lists:seq(1, 10)] end),
         within(1000, fun() -> lists:uniq([got(Caller) || Caller <- Callers]) end)
     end, [{died, power_cut}]},
    {"You have your answer, and then the server dies. What's in your mailbox?",
     fun() ->
         S = start(0, fun up/2),
         {ok, 1} = ask(S, up),
         exit(S, kill), gone(S), calm(),
         mailbox()
     end, []}
].

up(up, N) -> {N + 1, N + 1}.
think_forever() -> receive never -> ok end.
mailbox() -> {messages, Messages} = process_info(self(), messages), Messages.

%% Somebody else does this, and now waits for an answer. got says what they got.
someone(Fun) ->
    Me = self(),
    Someone = spawn(fun() ->
        {Pid, Ref} = spawn_monitor(fun() -> exit({got, Fun()}) end),
        wait_until(fun() -> process_info(Pid, status) =:= {status, waiting} end),
        Me ! {self(), waits},
        receive {'DOWN', Ref, _, _, {got, Answer}} -> receive {what, Who} -> Who ! {self(), Answer} end end
    end),
    receive {Someone, waits} -> Someone end.
got(Someone) -> Someone ! {what, self()}, receive {Someone, Answer} -> Answer end.
