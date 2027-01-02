-module(many).
%% Milestones 9 and 11 of ../CAPSTONE.md on one machine: 10,000 programs, one journal, steps in cages, and new
%% code while they run. It needs same_bug (04/09) and cage (04/10):
%%   R=../../../languages/erlang/04-let-it-crash/exercises
%%   cp $R/09-*/.solutions/solution.erl /tmp/same_bug.erl; cp $R/10-*/.solutions/solution.erl /tmp/cage.erl
%%   erlc -o /tmp /tmp/same_bug.erl /tmp/cage.erl many.erl && cd /tmp && erl -noshell -s many go
-compile([export_all, nowarn_export_all]).

%% ---- the journal: one file for all programs. Mode `each` syncs for every entry, `together` for all that wait.
journal(File, Mode) -> spawn(fun() -> {ok, F} = file:open(File, [write, raw, binary]), journal_loop(F, Mode, 0) end).
journal_loop(F, Mode, Syncs) ->
    receive
        {write, P, Ref, E} ->
            All = [{P, Ref, E} | case Mode of together -> waiting(); each -> [] end],
            ok = file:write(F, [begin B = term_to_binary(E1), <<(byte_size(B)):32, (erlang:crc32(B)):32, B/binary>> end || {_, _, E1} <- All]), ok = file:datasync(F),
            [P1 ! {Ref1, ok} || {P1, Ref1, _} <- All], journal_loop(F, Mode, Syncs + 1);
        {syncs, P} -> P ! {syncs, Syncs}, journal_loop(F, Mode, Syncs)
    end.
waiting() -> receive {write, P, Ref, E} -> [{P, Ref, E} | waiting()] after 0 -> [] end.
call(P, W, X) -> Ref = monitor(process, P), P ! {W, self(), Ref, X}, receive {Ref, A} -> demonitor(Ref, [flush]), A end.

%% ---- a program is a process with its log. An entry says what was done, and not only the answer.
run(W, Id, {M, F, A}, Log) ->
    put(w, W#{id => Id}), put(log, Log), put(n, 0),
    try apply(M, F, A) of R -> case get(log) of [] -> {over, R}; Rest -> {does_not_fit, nobody_asked_for, Rest} end
    catch throw:X -> X; _:Why:Stack -> {bug, same_bug:bug({Why, Stack}), get(n)} end.
step(Do) ->
    #{id := Id, journal := J, hands := H} = get(w), N = get(n) + 1, put(n, N),
    case get(log) of
        [{N, Do, A} | Rest] -> put(log, Rest), A;
        [{N, Other, _} | _] -> throw({does_not_fit, N, Other, Do});
        [] -> A = H({Id, N}, Do), ok = call(J, write, {Id, {N, Do, A}}), put(mine, [{N, Do, A} | get_or(mine, [])]), A
    end.
get_or(K, D) -> case get(K) of undefined -> D; V -> V end.
wait() -> receive go_on -> ok end.

%% ---- hands: at most N steps at once, each in a cage
hands(N, Cage) -> P = spawn(fun() -> desk(N, queue:new()) end), fun(Key, Do) -> ok = call(P, may_i, x), A = Cage(fun() -> service(Key, Do) end), P ! done, A end.
%% A worker keeps one trace session for all its steps, and is told about everybody whom a step has started.
%% In 04/10, each cage looks at every process of the system. With a new session for each step, it's the
%% session that takes time.
worker() -> worker(trace:session_create(worker, self(), [])).
worker(S) -> receive {step, P, Ref, Fun} -> P ! {Ref, in_cage(S, Fun)}, worker(S) end.
in_cage(S, Fun) ->
    Me = self(), Limit = #{size => 1_000_000, kill => true, error_logger => false, include_shared_binaries => true},
    {Pid, Ref} = spawn_opt(fun() -> receive {Me, go} -> ok end, exit({caged, Fun()}) end, [monitor, {max_heap_size, Limit}]),
    1 = trace:process(S, Pid, true, [procs, set_on_spawn]), Pid ! {Me, go},
    R = receive {'DOWN', Ref, _, _, {caged, V}} -> {ok, V}; {'DOWN', Ref, _, _, killed} -> too_big; {'DOWN', Ref, _, _, Why} -> {crashed, Why}
        after 1000 -> exit(Pid, kill), too_long end,
    sweep(S), R.
sweep(S) ->
    D = trace:delivered(S, all), receive {trace_delivered, all, D} -> ok end,
    case started([]) of
        [] -> ok;
        Ps -> [exit(P, kill) || P <- Ps], [begin R = monitor(process, P), receive {'DOWN', R, _, _, _} -> ok end end || P <- Ps], sweep(S)
    end.
started(Ps) -> receive {trace, _, spawn, P, _} -> started([P | Ps]); T when element(1, T) =:= trace -> started(Ps) after 0 -> Ps end.
caged_by_workers(N) ->
    Ws = list_to_tuple([spawn(fun worker/0) || _ <- lists:seq(1, N)]), C = counters:new(1, []),
    fun(F) -> counters:add(C, 1, 1), W = element(counters:get(C, 1) rem N + 1, Ws), {ok, V} = call_step(W, F), V end.
call_step(W, F) -> Ref = make_ref(), W ! {step, self(), Ref, F}, receive {Ref, R} -> R end.
leftovers() ->
    W = spawn(fun worker/0), Before = length(processes()),
    Nest = fun() -> [spawn(fun() -> spawn(fun() -> receive never -> ok end end), receive never -> ok end end) || _ <- lists:seq(1, 50)], ok end,
    [{ok, ok} = call_step(W, Nest) || _ <- lists:seq(1, 1000)],
    io:format("1000 steps that start 100 processes each: ~b are left. Others: ~0p ~0p ~0p~n", [length(processes()) - Before,
        call_step(W, fun() -> receive never -> ok end end), call_step(W, fun() -> lists:seq(1, 10_000_000) end), element(1, call_step(W, fun() -> 1 = node() end))]), exit(W, kill).

desk(0, Q) -> receive done -> case queue:out(Q) of {{value, {P, Ref}}, Q1} -> P ! {Ref, ok}, desk(0, Q1); {empty, _} -> desk(1, Q) end; {may_i, P, Ref, _} -> desk(0, queue:in({P, Ref}, Q)) end;
desk(N, Q) -> receive done -> desk(N + 1, Q); {may_i, P, Ref, _} -> P ! {Ref, ok}, desk(N - 1, Q) end.
service({Id, N}, _) -> Id * 10 + N.

three(Id) -> [step({a, Id}), step({b, Id}), step({c, Id})].

speed(Mode, N, CageName) ->
    J = journal("/tmp/j.bin", Mode), Me = self(),
    Cage = case CageName of none -> fun(F) -> F() end; kept -> caged_by_workers(20); C -> fun(F) -> {ok, V} = C:run(F, #{time => 5000, memory => 10_000_000}), V end end,
    W = #{journal => J, hands => hands(20, Cage)},
    {Us, _} = timer:tc(fun() -> [spawn(fun() -> Me ! {over, run(W, Id, {many, three, [Id]}, [])} end) || Id <- lists:seq(1, N)], [receive {over, {over, [_, _, _]}} -> ok end || _ <- lists:seq(1, N)] end),
    J ! {syncs, self()}, receive {syncs, S} -> ok end, exit(J, kill),
    io:format("~5b programs, 3 steps each, sync ~-8w cage ~-5w: ~.2f s, ~b syncs~n", [N, Mode, CageName, Us / 1.0e6, S]).

without(_, {over, _}) -> over;
without(Id, {does_not_fit, N, {A, Id}, {B, Id}}) -> {does_not_fit, N, A, B};
without(_, R) -> R.

%% ---- new code. v1 has a bug for every second customer. v2 repairs it. v3 also asks for something else first.
code(Body) ->
    Src = "-module(trip). -export([go/1]). " ++ Body, {ok, T, _} = erl_scan:string(Src),
    Forms = split(T, [], []), {ok, trip, Bin} = compile:forms([F || X <- Forms, {ok, F} <- [erl_parse:parse_form(X)]]), {module, trip} = code:load_binary(trip, "trip", Bin).
split([], _, Fs) -> lists:reverse(Fs);
split([{dot, _} = D | T], F, Fs) -> split(T, [], [lists:reverse([D | F]) | Fs]);
split([X | T], F, Fs) -> split(T, [X | F], Fs).
upgrade() ->
    J = journal("/tmp/j2.bin", together), W = #{journal => J, hands => hands(20, fun(F) -> F() end)}, Me = self(),
    Start = fun(Id, Log) -> spawn_monitor(fun() -> R = run(W, Id, {trip, go, [Id]}, Log), Me ! {over, Id, R, Log ++ lists:reverse(get_or(mine, []))} end) end,
    Ends = fun(N) -> [receive {over, Id, R, L} -> {Id, R, L} end || _ <- lists:seq(1, N)] end,
    Count = fun(Es) -> [{K, length(L)} || {K, L} <- maps:to_list(maps:groups_from_list(fun({Id, R, _}) -> without(Id, R) end, Es))] end,
    Show = fun(Es) -> [io:format("    ~b x ~0p~n", [N, K]) || {K, N} <- Count(Es)] end,
    code("go(Id) -> A = many:step({seat, Id}), price(Id rem 2, A), many:step({charge, Id}). price(0, _) -> ok."),
    io:format("version 1:~n"), [Start(Id, []) || Id <- lists:seq(1, 600)], E1 = Ends(600), Show(E1),
    Bad = [{Id, L} || {Id, {bug, _, _}, L} <- E1],
    code("go(Id) -> many:step({hotel, Id}), A = many:step({seat, Id}), price(Id rem 2, A), many:step({charge, Id}). price(_, _) -> ok."),
    io:format("version 3, with a new first step:~n"), [Start(Id, L) || {Id, L} <- Bad], Show(Ends(300)),
    code("go(Id) -> price(Id rem 2, x), many:step({charge, Id}). price(_, _) -> ok."),
    io:format("version 4, without the seat:~n"), [Start(Id, L) || {Id, L} <- Bad], Show(Ends(300)),
    code("go(Id) -> A = many:step({seat, Id}), price(Id rem 2, A), many:step({charge, Id}). price(_, _) -> ok."),
    {Us, E2} = timer:tc(fun() -> [Start(Id, L) || {Id, L} <- Bad], Ends(300) end),
    io:format("version 2, repaired (~.1f ms):~n", [Us / 1000]), Show(E2),
    %% programs that wait for days are processes in old code
    V = fun(X) -> code("go(Id) -> many:step({seat, Id}), many:wait(), many:step({charge, " ++ X ++ "}).") end, V("old"),
    Ps = [element(1, Start(Id, [])) || Id <- lists:seq(1, 300)], timer:sleep(300), V("new"), code:purge(trip), timer:sleep(50),
    io:format("300 programs wait, and the code is loaded twice: ~b are alive~n", [length([P || P <- Ps, is_process_alive(P)])]).

go() -> logger:set_primary_config(level, none),
    speed(each, 1000, none), speed(together, 1000, none), speed(together, 10000, none), speed(together, 200, cage), speed(together, 10000, kept), leftovers(), upgrade(), halt().
