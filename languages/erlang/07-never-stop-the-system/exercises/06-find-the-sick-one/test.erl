-module(test).
-export([questions/0, init/1, handle_call/3, handle_cast/2]).
-import(find_the_sick_one, [sick/1]).
-import(lab, [wait_until/1]).

questions() -> [
    {"A thousand healthy ones", fun() -> diagnosis(#{}) end, []},
    {"Zoe works all the time",
     fun() -> diagnosis(#{zoe => loops_forever()}) end, [{zoe, loops}]},
    {"Zoe worked hard, and now she's at rest",
     fun() -> diagnosis(#{zoe => worked_hard()}) end, []},
    {"Bob keeps everything that he's ever seen, and still answers",
     fun() -> diagnosis(#{bob => never_forgets()}) end, [{bob, leaks}]},
    {"Ann waits for Ben, and Ben waits for Ann",
     fun() -> diagnosis(circle([ann, ben])) end, [{ann, {waits_for, ben}}, {ben, {waits_for, ann}}]},
    {"Three in a circle. Dan waits for one of them, and Eve waits for Dan",
     fun() ->
         Circle = #{ann := Ann} = circle([ann, ben, cat]),
         Dan = server(),
         Eve = server(),
         asks(Dan, Ann),
         asks(Eve, Dan),
         diagnosis(Circle#{dan => Dan, eve => Eve})
     end, [{ann, {waits_for, ben}}, {ben, {waits_for, cat}}, {cat, {waits_for, ann}}]},
    {"Ann waits for Ben, who's slow",
     fun() -> Ann = server(), Ben = slow(), asks(Ann, Ben), diagnosis(#{ann => Ann, ben => Ben}) end, []},
    {"Ann and Ben watch each other, and aren't waiting for an answer",
     fun() ->
         Ann = server(),
         Ben = server(),
         watches(Ann, Ben),
         watches(Ben, Ann),
         diagnosis(#{ann => Ann, ben => Ben})
     end, []},
    {"All of it at once, and ten others have ended",
     fun() ->
         Gone = #{N => has_ended() || N <- lists:seq(1, 10)},
         Circle = circle([ann, ben]),
         Sick = #{zoe => loops_forever(), bob => never_forgets()},
         diagnosis(maps:merge(Gone, maps:merge(Circle, Sick)))
     end, [{ann, {waits_for, ben}}, {ben, {waits_for, ann}}, {bob, leaks}, {zoe, loops}]}
].

%% Puts these among healthy ones, so that there are a thousand, and gives all of them to sick/1. The result
%% has names instead of pids. Whoever has no name is `healthy`.
diagnosis(Named) ->
    Pids = maps:values(Named) ++ [server() || _ <- lists:seq(map_size(Named) + 1, 1000)],
    Names = #{Pid => Name || Name := Pid <- Named},
    Name = fun(Pid) -> maps:get(Pid, Names, healthy) end,
    [at_rest(Pid) || Pid <- Pids, Name(Pid) =/= zoe],
    lists:sort([{Name(Pid), case Why of {waits_for, Other} -> {waits_for, Name(Other)}; _ -> Why end}
                || {Pid, Why} <- sick(lists:sort(Pids))]).

%% ---------------------------------------------------------------- the servers

server() -> {ok, Pid} = gen_server:start(test, [], []), Pid.

init(State) -> {ok, State}.
handle_call(_, _, State) -> {reply, yes, State}.
handle_cast({do, Fun}, State) -> Fun(), {noreply, State};
handle_cast({keep, Something}, State) -> {noreply, [lists:seq(1, Something) | State]}.

loops_forever() ->
    Pid = server(),
    gen_server:cast(Pid, {do, fun around/0}),
    wait_until(fun() -> not rests(Pid) end),
    Pid.
around() -> around().

worked_hard() ->
    Pid = server(),
    gen_server:cast(Pid, {do, fun() -> count_down(5_000_000) end}),
    yes = gen_server:call(Pid, are_you_done),
    Pid.
count_down(0) -> ok;
count_down(N) -> count_down(N - 1).

never_forgets() ->
    Pid = server(),
    gen_server:cast(Pid, {keep, 300_000}),
    yes = gen_server:call(Pid, are_you_done),
    Pid.

slow() -> Pid = server(), gen_server:cast(Pid, {do, fun() -> receive the_end -> ok end end}), at_rest(Pid).

has_ended() -> Pid = server(), gen_server:stop(Pid), Pid.

watches(Pid, Other) ->
    gen_server:cast(Pid, {do, fun() -> monitor(process, Other) end}),
    yes = gen_server:call(Pid, are_you_done).

%% Pid asks Other something, and waits for the answer as long as it takes.
asks(Pid, Other) ->
    gen_server:cast(Pid, {do, fun() -> gen_server:call(Other, something, infinity) end}),
    wait_until(fun() -> process_info(Pid, monitors) =:= {monitors, [{process, Other}]} end).

%% Everyone waits for the next one, and the last one for the first. They're held up until all have been told.
circle(Names) ->
    Servers = [{Name, slow()} || Name <- Names],
    Pids = [Pid || {_, Pid} <- Servers],
    Nexts = tl(Pids) ++ [hd(Pids)],
    [gen_server:cast(Pid, {do, fun() -> gen_server:call(Next, something, infinity) end})
     || {Pid, Next} <- lists:zip(Pids, Nexts)],
    [Pid ! the_end || Pid <- Pids],
    [wait_until(fun() -> process_info(Pid, monitors) =:= {monitors, [{process, Next}]} end)
     || {Pid, Next} <- lists:zip(Pids, Nexts)],
    maps:from_list(Servers).

rests(Pid) -> lists:member(process_info(Pid, status), [{status, waiting}, undefined]).
at_rest(Pid) -> wait_until(fun() -> rests(Pid) end), Pid.
