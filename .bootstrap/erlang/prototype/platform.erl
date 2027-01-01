-module(platform).
%% What the design in ../ASPECTS.md needs from Erlang itself. Run it in this folder, with OTP 29.2.1:
%%   erlc +debug_info -o /tmp target.erl platform.erl && erl -sname me -noshell -pa /tmp -s platform
%% Look at the output: this file prints results, and doesn't judge them.
-compile([export_all, nowarn_export_all]).
t(Name, F) -> {P, R} = spawn_monitor(fun() -> exit({ok, F()}) end), A = receive {'DOWN', R, _, _, {ok, V}} -> V; {'DOWN', R, _, _, W} -> {crash, W} after 15000 -> exit(P, kill), too_long end, io:format("~-22s ~0P~n", [Name, A, 30]).
%% which functions does a process reach? the target isn't changed
reached(F) ->
    {module, _} = code:ensure_loaded(target),
    T = spawn(fun() -> col([]) end), S = trace:session_create(x, T, []),
    trace:function(S, {target, '_', '_'}, true, [local]),
    {P, R} = spawn_monitor(fun() -> receive go -> F() end end), trace:process(S, P, true, [call]), P ! go,
    receive {'DOWN', R, _, _, _} -> ok end, Ref = trace:delivered(S, P), receive {trace_delivered, P, Ref} -> ok end, trace:session_destroy(S), T ! {get, self()}, receive {got, L} -> L end.
col(L) -> receive {trace, _, call, {_, F, A}} -> col([{F, length(A)} | L]); {get, P} -> P ! {got, lists:usort(L)} end.
start() ->
    logger:set_primary_config(level, none),
    t("trace, two at once", fun() -> Me = self(), [spawn(fun() -> Me ! {I, reached(fun() -> target:parse(I) end)} end) || I <- [<<"A!">>, <<"Bx">>]], [receive {I, L} -> {I, L} end || I <- [<<"A!">>, <<"Bx">>]] end),
    t("trace, cost of 2000", fun() -> {T, _} = timer:tc(fun() -> [reached(fun() -> target:parse(<<"A!">>) end) || _ <- lists:seq(1, 2000)] end), {ms, T div 1000} end),
    t("cover, two inputs", fun() -> {ok, _} = cover:compile_beam(target), target:parse(<<"A!">>), target:parse(<<"Bx">>), {ok, L} = cover:analyse(target, calls, function), [F || {F, N} <- L, N > 0] end),
    t("100,000 processes", fun() -> M0 = erlang:memory(processes), {T, Ps} = timer:tc(fun() -> [spawn(fun() -> receive {F, x} -> F ! y end end) || _ <- lists:seq(1, 100000)] end), M = erlang:memory(processes) - M0, {T2, _} = timer:tc(fun() -> [P ! {self(), x} || P <- Ps], [receive y -> ok end || _ <- Ps] end), #{spawn_ms => T div 1000, bytes_each => M div 100000, ask_all_ms => T2 div 1000} end),
    t("tcp on localhost", fun() -> {ok, L} = gen_tcp:listen(0, [binary, {active, false}, {ip, {127,0,0,1}}]), {ok, Port} = inet:port(L), spawn(fun() -> {ok, C} = gen_tcp:connect({127,0,0,1}, Port, [binary]), gen_tcp:send(C, <<"hello">>), timer:sleep(200) end), {ok, S} = gen_tcp:accept(L, 2000), gen_tcp:recv(S, 0, 2000) end),
    t("hot code", fun() -> V = fun(N) -> {ok, M, B} = compile:forms([{attribute, 1, module, hot}, {attribute, 1, export, [{loop, 1}]} | forms(N)]), code:load_binary(M, "hot", B) end, V(1), P = spawn(fun() -> hot:loop(5) end), Ask = fun() -> P ! {ask, self()}, receive A -> A after 300 -> none end end, A1 = Ask(), V(2), P ! switch, [A1, Ask(), P =:= P, is_process_alive(P)] end),
    t("rescue of two versions", fun() -> V = fun(N) -> {ok, M, B} = compile:forms([{attribute, 1, module, hot}, {attribute, 1, export, [{loop, 1}]} | forms(N)]), code:purge(M), code:load_binary(M, "hot", B) end, V(1), P = spawn(fun() -> hot:loop(5) end), R = monitor(process, P), P ! {ask, self()}, receive _ -> ok end, V(2), A1 = is_process_alive(P), V(3), receive {'DOWN', R, _, _, W} -> {A1, W} after 300 -> lives end end),
    t("other nodes", fun nodes_/0),
    t("trees give up", fun() -> process_flag(trap_exit, true), {ok, S} = supervisor:start_link(platform, x), receive {'EXIT', S, W} -> W after 1000 -> still_trying end end),
    t("blank ?___", fun() -> element(1, comp("f(?___) -> 1.")) end),
    t("blank ___", fun() -> element(1, comp("f(___) -> 1.")) end),
    t("catch without try", fun() -> {ok, _, _, W} = comp("f(X) -> catch hd(X)."), [D || {_, L} <- W, {_, _, D} <- L] end),
    t("own module name", fun() -> {ok, M, B, _} = comp("f(X) -> X * 2."), {module, _} = code:load_binary(M, "starter.erl", B), {M, M:f(21)} end),
    Loop = fun L() -> L() end, Bins = fun B(X) -> B([crypto:strong_rand_bytes(1000000) | X]) end,
    t("limits, loop", fun() -> limited(Loop, #{}) end),
    t("limits, traps exits", fun() -> limited(fun() -> process_flag(trap_exit, true), Loop() end, #{}) end),
    t("limits, memory", fun() -> limited(fun() -> (fun H(X) -> H([X, X | X]) end)([]) end, #{}) end),
    t("big binaries, default", fun() -> limited(fun() -> Bins([]) end, #{}) end),
    t("big binaries, counted", fun() -> limited(fun() -> Bins([]) end, #{include_shared_binaries => true}) end),
    t("safe, a function", fun() -> binary_to_term(term_to_binary(fun erlang:halt/1), [safe]) end),
    t("safe, a new atom", fun() -> element(1, element(2, catch_(fun() -> binary_to_term(<<131, 119, 9, "brand_new">>, [safe]) end))) end),
    t("a million atoms", fun() -> string:slice(os:cmd("ERL_CRASH_DUMP=/dev/null erl -noshell -eval 'spawn(fun() -> [list_to_atom([120 | integer_to_list(I)]) || I <- lists:seq(1, 1100000)] end), receive never -> ok end.' 2>&1"), 0, 50) end),
    halt().
%% compile a file called starter.erl whose module has another name
comp(Line) -> D = string:trim(os:cmd("mktemp -d")), F = filename:join(D, "starter"), ok = file:write_file(F ++ ".erl", ["-module(key_store).\n-export([f/1]).\n", Line, "\n"]),
    R = compile:file(F, [binary, return, no_error_module_mismatch]), ok = file:del_dir_r(D), R.
%% run it with a limit of 128 MB and half a second
limited(F, More) -> {P, R} = spawn_opt(F, [monitor, {max_heap_size, maps:merge(#{size => 16*1024*1024, kill => true, error_logger => false}, More)}]),
    receive {'DOWN', R, _, _, W} -> {limit, W} after 500 -> exit(P, kill), receive {'DOWN', R, _, _, W} -> {timeout, W} end end.
catch_(F) -> try {ok, F()} catch C:E -> {C, {E}} end.
init(x) -> {ok, {#{intensity => 3, period => 5}, [#{id => a, start => {platform, dier, []}}]}}.
dier() -> {ok, spawn_link(fun() -> exit(bad_config) end)}.
forms(N) -> [begin {ok, T, _} = erl_scan:string(Str), {ok, F} = erl_parse:parse_form(T), F end || Str <- ["loop(S) -> receive {ask, P} -> P ! {version, " ++ integer_to_list(N) ++ ", state, S}, loop(S); switch -> hot:loop(S) end."]].
nodes_() ->
    {ok, H, N} = peer:start(#{name => peer:random_name(), connection => standard_io}),
    Code = code:get_object_code(platform), {module, _} = erpc:call(N, code, load_binary, [platform, "platform", element(2, Code)]),
    P = spawn(N, fun() -> receive {F, hi} -> F ! {hello_from, node()} end, receive never -> ok end end), P ! {self(), hi}, A = receive {hello_from, X} -> X =:= N end,
    R = monitor(process, P), erlang:disconnect_node(N), B = receive {'DOWN', R, _, _, W} -> W end, Alive = {still_runs, erpc:call(N, erlang, is_process_alive, [P])},
    R2 = monitor(process, P), peer:stop(H), C = receive {'DOWN', R2, _, _, W2} -> W2 end, {same_code, A, after_split, B, Alive, after_death, C}.
