-module(carry).
%% Is the capstone in ../ASPECTS.md possible in little code, and does it keep its promise?
%% Run it in this folder, with OTP 29.2.1:
%%   erlc -o /tmp carry.erl && erl -sname me -noshell -pa /tmp -s carry
-compile([export_all, nowarn_export_all]).

%% ------------------------------------------------------------ a program that must finish
%% It reads from top to bottom, and knows nothing about crashes, files or machines.
trip(Who) ->
    Seat = step({reserve, Who}),
    step({charge, Who}),
    case wait_for(confirm, 3 * 24 * 3600) of
        confirm -> step({ticket, Seat}), {travels, Seat};
        timeout -> step({refund, Who}), step({release, Seat}), canceled
    end.

%% ------------------------------------------------------------ the engine
step(Do) -> once(fun(Key) -> ask(world(), {do, Key, Do}) end).

wait_for(What, Seconds) ->
    Until = once(fun(_) -> ask(world(), now) + Seconds end),
    once(fun({Id, _}) -> ask(world(), {wait, Id, What, Until}) end).

%% What was done before is only read from the log. What's new is done, and then written down.
once(F) ->
    C = #{id := Id, log := Log, replay := Replay} = get(carry),
    case Replay of
        [R | Rest] -> put(carry, C#{replay := Rest}), R;
        [] ->
            point(), R = F(key(C, {Id, length(Log)})), point(),
            New = Log ++ [R], save(C, New), point(),
            put(carry, C#{log := New}), R
    end.

%% Take a program over: no older owner can write from now on. Then continue with the newest log.
carry_on(Id, Fun, Epoch, Opts) ->
    C = Opts#{id => Id, epoch => Epoch},
    Logs = most(C, {promise, Id, Epoch}), point_(C),
    {_, _, Log} = lists:max([{E, length(L), L} || {E, L} <- Logs]),
    save(C, Log), put(carry, C#{log => Log, replay => Log}), point(),
    R = Fun(), ask(world(), {finished, Id, R}).

save(C = #{id := Id, epoch := E}, Log) -> most(C, {write, Id, E, Log}).

%% Ask all three, and go on with the first two that agree. Without them: die.
most(#{replicas := Rs}, Q) ->
    Ref = make_ref(), [R ! {Ref, self(), Q} || R <- Rs], wait_most(Ref, 2, 0, []).
wait_most(_, 0, _, As) -> As;
wait_most(_, _, 2, _) -> exit(somebody_else_took_over);
wait_most(Ref, N, No, As) ->
    receive {Ref, {ok, A}} -> wait_most(Ref, N - 1, No, [A | As]); {Ref, no} -> wait_most(Ref, N, No + 1, As)
    after 3000 -> exit(no_majority) end.

%% One copy of the logs. It obeys whoever has the highest epoch.
replica(Mode, S) ->
    receive
        {Ref, P, {promise, Id, E}} ->
            {Promised, AE, L} = maps:get(Id, S, {{0, 0}, {0, 0}, []}),
            case E > Promised orelse Mode =:= no_epochs of
                true -> P ! {Ref, {ok, {AE, L}}}, replica(Mode, S#{Id => {E, AE, L}});
                false -> P ! {Ref, no}, replica(Mode, S)
            end;
        {Ref, P, {write, Id, E, L}} ->
            {Promised, _, _} = maps:get(Id, S, {{0, 0}, {0, 0}, []}),
            case E >= Promised orelse Mode =:= no_epochs of
                true -> P ! {Ref, {ok, ok}}, replica(Mode, S#{Id => {E, E, L}});
                false -> P ! {Ref, no}, replica(Mode, S)
            end;
        {Ref, P, ids} -> P ! {Ref, maps:keys(S)}, replica(Mode, S)
    end.

%% ------------------------------------------------------------ everything outside: bank, airline, clock
%% A request with a key that it has seen gets the same answer again, and does nothing.
world(S = #{done := Done, did := Did, now := Now, signals := Sig, results := Rs, waiting := Ws, jump := Jump, tell := Tell}) ->
    receive
        {Ref, P, {do, Key, Do}} ->
            case Done of
                #{Key := {Do, A}} -> P ! {Ref, A}, world(S);
                #{Key := {Other, A}} -> P ! {Ref, A}, world(S#{did := [{same_key, Other, Do} | Did]});
                _ -> A = answer(Do, Did), P ! {Ref, A}, world(S#{done := Done#{Key => {Do, A}}, did := [Do | Did], tell := tell(Do, Tell)})
            end;
        {Ref, P, now} -> P ! {Ref, Now}, world(S);
        %% If the test says so, time passes as soon as somebody waits. No test depends on real time.
        {Ref, P, {wait, Id, What, Until}} -> world(wake(S#{waiting := [{Ref, P, Id, What, Until}], now := Now + Jump}, Ws));
        {jump, Seconds} -> world(S#{jump := Seconds});
        {signal, Id, What} -> world(wake(S#{signals := Sig#{{Id, What} => yes}}, []));
        {Ref, P, {finished, Id, R}} -> P ! {Ref, ok}, world(S#{results := [{Id, R} | Rs]});
        {Ref, P, {tell_after, N}} -> world(S#{tell := {N, Ref, P}});
        {Ref, P, report} -> P ! {Ref, {lists:sort(Did), lists:usort(Rs)}}, world(S)
    end.
wake(S = #{waiting := Ws, now := Now, signals := Sig}, More) ->
    Left = [W || W = {Ref, P, Id, What, Until} <- Ws,
        case Sig of #{{Id, What} := _} -> P ! {Ref, What}, false; _ when Now >= Until -> P ! {Ref, timeout}, false; _ -> true end],
    S#{waiting := Left ++ More}.
tell({charge, _}, {1, Ref, P}) -> P ! {Ref, now}, never;
tell({charge, _}, {N, Ref, P}) -> {N - 1, Ref, P};
tell(_, T) -> T.
answer({reserve, _}, Did) -> {seat, length([1 || {reserve, _} <- Did]) + 1};
answer(_, _) -> ok.
new_world() -> spawn(fun() -> world(#{done => #{}, did => [], now => 0, signals => #{}, results => [], waiting => [], jump => 0, tell => never}) end).

ask(P, Q) -> Ref = make_ref(), P ! {Ref, self(), Q}, receive {Ref, A} -> A after 20000 -> exit({no_answer, Q}) end.
world() -> maps:get(world, get(carry)).
key(#{mode := no_keys}, {Id, _}) -> {Id, make_ref()};
key(_, K) -> K.

%% ------------------------------------------------------------ breaking it
%% Every point() is a place where the machine can stop: for good, or only for a while.
point() -> point_(get(carry)).
point_(#{stop_at := {N, How, Tell}}) ->
    Here = nvl(get(points)) + 1, put(points, Here),
    case Here of N -> stop(How, Tell); _ -> ok end;
point_(_) -> ok.
nvl(undefined) -> 0; nvl(N) -> N.
stop(die, _) -> exit(power_failure);
stop(freeze, Tell) -> Tell ! {frozen, self()}, receive go_on -> ok end.

machine(N, W, Reps, Mode, Stop) ->
    Me = self(),
    spawn_monitor(fun() -> carry_on(t1, fun() -> trip(ann) end, {N, N}, #{world => W, replicas => Reps, mode => Mode, stop_at => setelement(3, Stop, Me)}) end).
ended({P, R}) -> receive {'DOWN', R, _, _, W} -> W; {frozen, P} -> frozen after 5000 -> stuck end.

%% Machine 1 dies at point A, and its copy of the log is gone. 2 takes over and dies at point B, while
%% the first copy is back, with what it knew. 3 finishes.
two_deaths(Mode, Confirmed, A, B) ->
    W = new_world(), Reps = [R1, R2, _] = [spawn(fun() -> replica(Mode, #{}) end) || _ <- [1, 2, 3]],
    case Confirmed of true -> W ! {signal, t1, confirm}; false -> W ! {jump, 4 * 24 * 3600} end,
    X = ended(machine(1, W, Reps, Mode, {A, die, x})), erlang:suspend_process(R1),
    Y = case X of normal -> normal; _ -> ended(machine(2, W, Reps, Mode, {B, die, x})) end,
    erlang:resume_process(R1), erlang:suspend_process(R2),
    Z = case Y of normal -> normal; _ -> ended(machine(3, W, Reps, Mode, {0, die, x})) end,
    Rep = ask(W, report), [exit(P, kill) || P <- [W | Reps]], {Z, Rep}.

%% Machine 1 only freezes, at point A, after the three days are over. The confirmation comes late, and
%% 2 takes over until point B. Then 1 wakes up and goes on, and 2 after it.
two_owners(Mode, A, B) ->
    W = new_world(), Reps = [spawn(fun() -> replica(Mode, #{}) end) || _ <- [1, 2, 3]],
    W ! {jump, 4 * 24 * 3600},
    M1 = {P1, _} = machine(1, W, Reps, Mode, {A, freeze, x}), X = ended(M1), W ! {signal, t1, confirm},
    Y = case X of
        frozen -> M2 = {P2, _} = machine(2, W, Reps, Mode, {B, freeze, x}), Y1 = ended(M2), P1 ! go_on, E1 = ended(M1),
                  E2 = case Y1 of frozen -> P2 ! go_on, ended(M2); _ -> Y1 end, {E1, E2};
        _ -> X end,
    Rep = ask(W, report), [exit(P, kill) || P <- [W | Reps]], {Y, Rep}.

travels() -> {lists:sort([{reserve, ann}, {charge, ann}, {ticket, {seat, 1}}]), [{t1, {travels, {seat, 1}}}]}.
canceled() -> {lists:sort([{reserve, ann}, {charge, ann}, {refund, ann}, {release, {seat, 1}}]), [{t1, canceled}]}.

pmap(F, L) -> Me = self(), [receive {R, V} -> V end || R <- [begin R = make_ref(), spawn(fun() -> Me ! {R, F(X)} end), R end || X <- L]].
batches(_, []) -> [];
batches(F, L) -> {A, B} = lists:split(min(50, length(L)), L), pmap(F, A) ++ batches(F, B).

count(Name, Rs) ->
    Bad = [B || {false, B} <- Rs],
    io:format("~-46s ~5b of ~5b right~s~n", [Name, length(Rs) - length(Bad), length(Rs), case Bad of [] -> ""; [B | _] -> io_lib:format(", first wrong: ~0p", [B]) end]).

start() ->
    logger:set_primary_config(level, none),
    N = lists:seq(1, 22),
    Dies = fun(Mode, C) -> Want = case C of true -> travels(); false -> canceled() end,
        batches(fun({A, B}) -> {normal, Rep} = two_deaths(Mode, C, A, B), {Rep =:= Want, {A, B, Rep}} end, [{A, B} || A <- N, B <- N]) end,
    Late = fun(Mode) -> batches(fun({A, B}) -> {_, Rep} = two_owners(Mode, A, B), {Rep =:= travels() orelse Rep =:= canceled(), {A, B, Rep}} end, [{A, B} || A <- N, B <- N]) end,
    count("two machines die, confirmed in time", Dies(carry, true)),
    count("two machines die, never confirmed", Dies(carry, false)),
    count("the first machine was only slow", Late(carry)),
    count("old way: save the status after each step", Dies(no_keys, true)),
    count("old way, one machine, between two steps", batches(fun(A) -> {_, Rep} = two_deaths(no_keys, true, A, 99), {Rep =:= travels(), {A, Rep}} end, [5, 8, 11, 14])),
    count("old way: take over after a timeout, no epochs", Late(no_epochs)),
    machines(3000), halt().

%% ------------------------------------------------------------ the same engine on three real nodes
machines(Count) ->
    W = new_world(), Me = self(),
    Peers = [begin {ok, H, N} = peer:start(#{name => peer:random_name(), connection => standard_io, args => ["-kernel", "prevent_overlapping_partitions", "false"]}),
        {_, B, F} = code:get_object_code(carry), {module, _} = erpc:call(N, code, load_binary, [carry, F, B]), {H, N} end || _ <- [1, 2, 3]],
    Nodes = [N || {_, N} <- Peers], [pong = erpc:call(A, net_adm, ping, [B]) || A <- Nodes, B <- Nodes],
    Reps = [spawn(N, fun() -> replica(carry, #{}) end) || N <- Nodes],
    Mains = [spawn(N, fun() -> node_main(I, Nodes, Reps, W, Count, Me) end) || {I, N} <- lists:enumerate(Nodes)], [receive ready -> ok end || _ <- Nodes],
    Ref = make_ref(), W ! {Ref, Me, {tell_after, Count div 2}}, [P ! start || P <- Mains], receive {Ref, now} -> ok end,
    erpc:cast(hd(Nodes), erlang, halt, [1, [{flush, false}]]),
    wait_until(fun() -> not lists:member(hd(Nodes), erpc:call(lists:last(Nodes), erlang, nodes, [])) end),
    [W ! {signal, I, confirm} || I <- lists:seq(1, Count)],
    T0 = erlang:monotonic_time(millisecond), wait_until(fun() -> {_, R} = ask(W, report), length(R) =:= Count end),
    {Did, Rs} = ask(W, report), C = [X || {charge, X} <- Did],
    io:format("three nodes, ~b programs, one node killed before any of them had finished: ~b finished ~b ms later, ~b charged, ~b of them twice~n",
        [Count, length([1 || {_, {travels, _}} <- Rs]), erlang:monotonic_time(millisecond) - T0, length(lists:usort(C)), length(C) - length(lists:usort(C))]).
wait_until(F) -> case F() of true -> ok; false -> timer:sleep(5), wait_until(F) end.

%% Each node owns every third program. If a node is gone, the next one takes its programs.
node_main(I, Nodes, Reps, W, Count, Boss) ->
    ok = net_kernel:monitor_nodes(true), Opts = #{world => W, replicas => Reps, mode => carry},
    Run = fun(Owner, Epoch) -> [spawn(fun() -> carry_on(Id, fun() -> trip(Id) end, {Epoch, I}, Opts) end) || Id <- lists:seq(1, Count), Id rem 3 =:= Owner - 1] end,
    Boss ! ready, receive start -> Run(I, 1) end, node_loop(I, Nodes, Run).
node_loop(I, Nodes, Run) ->
    receive {nodedown, N} ->
        case [J || {J, M} <- lists:enumerate(Nodes), M =:= N, I =:= J rem 3 + 1] of [J] -> Run(J, 2); [] -> ok end, node_loop(I, Nodes, Run)
    ; _ -> node_loop(I, Nodes, Run) end.
