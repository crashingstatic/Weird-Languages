-module(habits).
%% The riskiest exercises of ../ASPECTS.md, each solved twice: the Erlang way, and the way that an
%% experienced C or Java developer would. One test must accept the first and reject the second, which
%% still has to pass the ordinary question. In .bootstrap/erlang/prototype, with OTP 29.2.1:
%%   erlc -o /tmp habits.erl && erl -noshell -pa /tmp -s habits
%% 03/07 uses real time, so on a busy machine its old way can pass. The real exercise will use a clock.
-compile([export_all, nowarn_export_all]).

start() ->
    logger:set_primary_config(level, none),
    Rs = [check(E) || E <- exercises()],
    io:format("~n~b of ~b: the new way passes, and the old way answers only the ordinary question~n", [length([1 || true <- Rs]), length(Rs)]),
    halt(case lists:all(fun(R) -> R end, Rs) of true -> 0; false -> 1 end).

check({Name, New, Old, Ordinary, Hard}) ->
    Got = [ask(Q, I) || I <- [New, Old], Q <- [Ordinary, Hard]],
    Ok = case Got of [yes, yes, yes, H] when H =/= yes -> true; _ -> false end,
    io:format("~s  ~-28s old way: ~0P~n", [case Ok of true -> "ok "; false -> "BAD" end, Name, lists:nth(4, Got), 9]),
    Ok orelse io:format("     ~0P~n", [Got, 40]), Ok.

%% Each question runs in its own process, with limits on time and memory.
ask(Q, I) ->
    {P, R} = spawn_opt(fun() -> exit({answer, Q(I)}) end, [monitor, {max_heap_size, #{size => 20000000, kill => true, error_logger => false}}]),
    receive {'DOWN', R, _, _, {answer, true}} -> yes; {'DOWN', R, _, _, {answer, X}} -> {no, X}; {'DOWN', R, _, _, Why} -> {crash, Why}
    after 2000 -> exit(P, kill), receive {'DOWN', R, _, _, _} -> too_long end end.

%% ---------------------------------------------------------------- helpers
is(Got, Want) -> Got =:= Want orelse Got.
call(P, Q) -> call(P, Q, infinity).
call(P, Q, Ms) -> R = make_ref(), P ! {self(), R, Q}, receive {R, A} -> A after Ms -> timeout end.
reply({From, R}, A) -> From ! {R, A}.
server(State, Handle) -> spawn(fun() -> loop(State, Handle) end).
loop(S, H) -> receive {F, R, Q} -> loop(H(Q, {F, R}, S), H) end.
wait_until(F) -> case F() of true -> true; false -> timer:sleep(1), wait_until(F) end.
%% A process in between, which holds back the first N messages until all N are there.
between(P, N) -> spawn(fun() -> Ms = [receive M -> M end || _ <- lists:seq(1, N)], [P ! M || M <- Ms], forward(P) end).
forward(P) -> receive M -> P ! M, forward(P) end.
both(Fs) -> T = self(), Rs = [begin R = make_ref(), spawn(fun() -> T ! {R, F()} end), R end || F <- Fs], [receive {R, A} -> A end || R <- Rs].
crashes(F) -> try F() of _ -> false catch _:_ -> true end.

exercises() -> [
%% 01
{"01/06 all-or-nothing",
 #{new => fun maps:from_list/1, read => fun maps:get/2, batch => fun(Cs, S) -> lists:foldl(fun({add, K, N}, M) -> M#{K := maps:get(K, M) + N} end, S, Cs) end},
 #{new => fun(L) -> T = ets:new(t, []), ets:insert(T, L), T end, read => fun(K, T) -> ets:lookup_element(T, K, 2) end,
   batch => fun(Cs, T) -> [ets:update_counter(T, K, N) || {add, K, N} <- Cs], T end},
 fun(#{new := N, read := R, batch := B}) -> R(a, B([{add, a, 5}], N([{a, 1}, {b, 2}]))) =:= 6 end,
 fun(#{new := N, read := R, batch := B}) -> S = N([{a, 1}, {b, 2}]), true = crashes(fun() -> B([{add, a, 5}, {add, z, 1}], S) end), is({R(a, S), R(b, S)}, {1, 2}) end},
{"01/07 read-a-header",
 fun(<<1, T, L:16, B:L/binary>>) -> {ok, T, B}; (_) -> error end,
 fun(B) when byte_size(B) < 4 -> error; (B) -> L = binary:at(B, 2) * 256 + binary:at(B, 3), case binary:at(B, 0) =:= 1 andalso byte_size(B) >= 4 + L of true -> {ok, binary:at(B, 1), binary:part(B, 4, L)}; false -> error end end,
 fun(R) -> {R(<<1, 7, 0, 2, "hi">>), R(<<1, 7, 0, 9, "hi">>), R(<<1>>)} =:= {{ok, 7, <<"hi">>}, error, error} end,
 fun(R) -> is(R(<<1, 7, 0, 2, "hi", "xyz">>), error) end},
{"01/08 states-not-flags",
 fun(new, {hello, N}) -> {ready, N, []}; ({ready, N, Said}, {say, T}) -> {ready, N, [{N, T} | Said]}; ({ready, _, Said}, bye) -> {closed, Said} end,
 fun(new, E) -> flags(#{ready => false, closed => false, said => []}, E); (S, E) -> flags(S, E) end,
 fun(Step) -> S = lists:foldl(fun(E, A) -> Step(A, E) end, new, [{hello, ann}, {say, hi}, bye]), said(S) =:= [{ann, hi}] andalso crashes(fun() -> Step(S, {say, more}) end) andalso crashes(fun() -> Step(new, {say, hi}) end) end,
 fun(Step) -> S = lists:foldl(fun(E, A) -> Step(A, E) end, new, [{hello, ann}, bye]), try Step(S, {hello, bob}) of X -> {went_on, X} catch _:_ -> true end end},
{"01/09 change-the-past",
 fun(N, E, Es) -> balance(lists:sublist(Es, N - 1) ++ [E | lists:nthtail(N, Es)]) end,
 fun(N, {in, New}, Es) -> {in, Was} = lists:nth(N, Es), balance(Es) + New - Was end,
 fun(Fix) -> Fix(1, {in, 90}, [{in, 100}, {out, 30}]) =:= 60 end,
 fun(Fix) -> is(Fix(2, {in, 10}, [{in, 100}, {in, 50}, {out, 120}]), 110) end},
{"01/10 frames", fun frames_new/2, fun frames_old/2,
 fun(Feed) -> element(1, Feed(<<2, "hi", 3, "you">>, <<>>)) =:= [<<"hi">>, <<"you">>] end,
 fun(Feed) -> {Fs, _} = lists:foldl(fun(B, {Acc, S}) -> {F, S1} = Feed(<<B>>, S), {Acc ++ F, S1} end, {[], <<>>}, binary_to_list(<<2, "hi", 3, "you">>)), Fs =:= [<<"hi">>, <<"you">>] end},
%% 02
{"02/04 one-owner",
 #{start => fun(B) -> server(B, fun({take, N}, F, S) when N =< S -> reply(F, ok), S - N; ({take, _}, F, S) -> reply(F, no), S end) end, take => fun(P, N) -> call(P, {take, N}) end},
 #{start => fun(B) -> server(B, fun(get, F, S) -> reply(F, S), S; ({set, V}, F, _) -> reply(F, ok), V end) end,
   take => fun(P, N) -> case call(P, get) of B when B >= N -> call(P, {set, B - N}); _ -> no end end},
 fun(#{start := S, take := T}) -> P = S(100), [T(P, 60), T(P, 60)] =:= [ok, no] end,
 fun(#{start := S, take := T}) -> P = between(S(100), 2), is(lists:sort(both([fun() -> T(P, 100) end, fun() -> T(P, 100) end])), [no, ok]) end},
{"02/05 send-the-change",
 #{start => fun(V) -> server(V, fun({change, G}, F, S) -> N = G(S), reply(F, N), N end) end, change => fun(P, G) -> call(P, {change, G}) end},
 #{start => fun(V) -> server({0, V}, fun(get, F, S) -> reply(F, S), S; ({put, Ver, V1}, F, {Ver, _}) -> reply(F, ok), {Ver + 1, V1}; ({put, _, _}, F, S) -> reply(F, again), S end) end, change => fun optimistic/2},
 fun(#{start := S, change := C}) -> P = S(1), C(P, fun(X) -> X + 1 end), C(P, fun(X) -> X * 10 end) =:= 20 end,
 fun(#{start := S, change := C}) -> T = self(), P = between(S(1), 2), G = fun(X) -> T ! ran, X + 1 end, both([fun() -> C(P, G) end, fun() -> C(P, G) end]), is(count(ran), 2) end},
{"02/06 answer-later",
 fun(Slow) -> server(0, fun(slow, F, S) -> spawn(fun() -> reply(F, Slow()) end), S; (quick, F, S) -> reply(F, quick), S end) end,
 fun(Slow) -> server(0, fun(slow, F, S) -> reply(F, Slow()), S; (quick, F, S) -> reply(F, quick), S end) end,
 fun(St) -> P = St(fun() -> done end), {call(P, slow), call(P, quick)} =:= {done, quick} end,
 fun(St) -> T = self(), P = St(fun() -> T ! {ready, self()}, receive go -> done end end), spawn(fun() -> call(P, slow) end), receive {ready, W} -> A = call(P, quick, 500), W ! go, is(A, quick) end end},
{"02/07 process-per-thing",
 #{start => fun(Fs) -> list_to_tuple([server(0, fun(poke, F, S) -> reply(F, G(S)), S + 1 end) || G <- Fs]) end, poke => fun(T, I) -> call(element(I, T), poke, 300) end},
 #{start => fun(Fs) -> server({list_to_tuple(Fs), #{}}, fun({poke, I}, F, {T, M}) -> N = maps:get(I, M, 0), reply(F, (element(I, T))(N)), {T, M#{I => N + 1}} end) end, poke => fun(P, I) -> call(P, {poke, I}, 300) end},
 fun(#{start := S, poke := P}) -> X = S([fun(N) -> {a, N} end, fun(N) -> {b, N} end]), [P(X, 1), P(X, 1), P(X, 2)] =:= [{a, 0}, {a, 1}, {b, 0}] end,
 fun(#{start := S, poke := P}) -> X = S([fun forever/1, fun(N) -> {b, N} end]), timeout = P(X, 1), is(P(X, 2), {b, 0}) end},
{"02/08 make-them-wait",
 #{start => fun() -> server({[], []}, fun bounded/3) end, put => fun(P, X) -> call(P, {put, X}) end, get => fun(P) -> call(P, get) end},
 #{start => fun() -> server([], fun({put, _}, F, [_] = S) -> reply(F, full), S; ({put, X}, F, []) -> reply(F, ok), [X]; (get, F, [X]) -> reply(F, {ok, X}), []; (get, F, []) -> reply(F, empty), [] end) end,
   put => fun Put(P, X) -> case call(P, {put, X}) of full -> timer:sleep(1), Put(P, X); ok -> ok end end, get => fun(P) -> {ok, X} = call(P, get), X end},
 fun(#{start := S, put := P, get := G}) -> Q = S(), P(Q, a), spawn(fun() -> P(Q, b) end), A = G(Q), timer:sleep(20), [A, G(Q)] =:= [a, b] end,
 fun(#{start := S, put := P}) -> Q = S(), P(Q, a), erlang:trace(Q, true, ['receive']), spawn(fun() -> P(Q, b) end), timer:sleep(100), is(received(), 1) end},
{"02/10 are-we-done", fun crawl_new/3, fun crawl_old/3,
 fun(W) -> lists:sort(W([1], fun(N) when N < 5 -> {N, [N + 1]}; (N) -> {N, []} end, 3)) =:= [1, 2, 3, 4, 5] end,
 fun(W) -> B = server([], fun(here, F, L) when length(L) =:= 2 -> [reply(X, go) || X <- [F | L]], []; (here, F, L) -> [F | L] end),
    lists:sort(W([0], fun(0) -> timer:sleep(20), {0, [1, 2, 3]}; (N) -> go = call(B, here), {N, []} end, 3)) =:= [0, 1, 2, 3] end},
%% 03
{"03/05 late-answer", fun call/3, fun(P, Q, Ms) -> P ! {self(), answer, Q}, receive {answer, A} -> A after Ms -> timeout end end,
 fun(Ask) -> P = server(0, fun(Q, F, S) -> reply(F, {re, Q}), S end), Ask(P, one, 500) =:= {re, one} end,
 fun(Ask) -> P = server(0, fun(one, F, S) -> receive go -> reply(F, {re, one}) end, S; (Q, F, S) -> reply(F, {re, Q}), S end), timeout = Ask(P, one, 30), P ! go, is(Ask(P, two, 500), {re, two}) end},
{"03/07 whole-deadline", fun(Ms) -> T = erlang:monotonic_time(millisecond) + Ms, collect_until(T, []) end, fun(Ms) -> collect_each(Ms, []) end,
 fun(C) -> [self() ! M || M <- [1, 2, done]], C(100) =:= [1, 2] end,
 fun(C) -> is(ask_for(fun() -> T = self(), spawn(fun Drip() -> T ! x, timer:sleep(20), Drip() end), C(100) end, 1500), timeout) end},
{"03/08 urgent-first", fun(T) -> spawn(fun() -> urgent(T, 0) end) end, fun(T) -> spawn(fun() -> fifo(T, 0) end) end,
 fun(St) -> P = St(self()), P ! job, P ! job, timer:sleep(10), P ! stop, receive {did, N} -> N =:= 2 end end,
 fun(St) -> P = St(self()), erlang:suspend_process(P), [P ! job || _ <- lists:seq(1, 10000)], P ! stop, erlang:resume_process(P), receive {did, N} -> is(N, 0) end end},
{"03/09 two-transfers-meet", fun account_new/1, fun account_old/1, fun(A) -> [X, Y] = [A(10), A(10)], ok = call(X, {pay, Y, 3}), {call(X, balance), call(Y, balance)} =:= {7, 13} end,
 fun(A) -> [X, Y] = Ps = [A(10), A(10)], [erlang:suspend_process(P) || P <- Ps], T = self(), [spawn(fun() -> T ! call(P, {pay, Q, 1}) end) || {P, Q} <- [{X, Y}, {Y, X}]],
   wait_until(fun() -> lists:all(fun(P) -> process_info(P, message_queue_len) =:= {message_queue_len, 1} end, Ps) end), [erlang:resume_process(P) || P <- Ps], is([receive ok -> ok after 300 -> stuck end || _ <- Ps], [ok, ok]) end},
%% 04
{"04/04 poisoned", fun() -> keeper(fun() -> summer([]) end) end, fun() -> spawn(fun() -> careful([]) end) end,
 fun(St) -> P = St(), [call(P, {add, N}) || N <- [1, 2]], call(P, total) =:= 3 end,
 fun(St) -> P = St(), call(P, {add, oops}), _ = call(P, total, 100), call(P, {add, 1}), is(call(P, total, 100), 1) end},
{"04/05 lock-holder-dies", fun() -> server(free, fun lock_new/3) end, fun() -> server({free, []}, fun lock_old/3) end,
 fun(St) -> L = St(), with(L, fun() -> a end), with(L, fun() -> b end) =:= b end,
 fun(St) -> L = St(), T = self(), P = spawn(fun() -> with(L, fun() -> T ! in, receive never -> ok end end) end), receive in -> ok end, exit(P, kill), is(ask_for(fun() -> with(L, fun() -> mine end) end, 300), mine) end},
{"04/06 stop-anything", fun(F, Ms) -> {P, R} = spawn_monitor(fun() -> exit({ok, F()}) end), receive {'DOWN', R, _, _, {ok, V}} -> V after Ms -> exit(P, kill), receive {'DOWN', R, _, _, _} -> too_long end end end, fun ask_for/2,
 fun(L) -> L(fun() -> 42 end, 100) =:= 42 end, fun(L) -> T = self(), too_long_or(L(fun() -> T ! {me, self()}, forever(0) end, 50)), receive {me, P} -> A = is_process_alive(P), exit(P, kill), is({alive, A}, {alive, false}) end end},
{"04/07 everyone-goes", fun(F, L) -> {P, R} = spawn_monitor(fun() -> T = self(), Ps = [spawn_link(fun() -> T ! {self(), F(X)} end) || X <- L], exit({ok, [receive {Q, V} -> V end || Q <- Ps]}) end), receive {'DOWN', R, _, P, {ok, V}} -> V; {'DOWN', R, _, P, _} -> error end end,
 fun(F, L) -> Ps = [spawn_monitor(fun() -> exit({ok, F(X)}) end) || X <- L], gather(Ps, []) end,
 fun(M) -> M(fun(X) -> X * 2 end, [1, 2, 3]) =:= [2, 4, 6] end,
 fun(M) -> T = self(), error = M(fun(1) -> timer:sleep(20), error(oops); (_) -> T ! {me, self()}, receive never -> ok end end, [1, 2, 3]), timer:sleep(20), is([{alive, receive {me, P} -> is_process_alive(P) end} || _ <- [2, 3]], [{alive, false}, {alive, false}]) end},
{"04/09 same-bug", fun({R, [{M, F, _, _} | _]}) -> {kind(R), M, F} end, fun({R, _}) -> R end,
 fun(B) -> B(boom(fun parse_a/1, 1)) =/= B(boom(fun(X) -> X + a end, 1)) end, fun(B) -> [A1, A2, C] = [B(boom(fun parse_a/1, 1)), B(boom(fun parse_a/1, 2)), B(boom(fun parse_b/1, 1))], is({A1 =:= A2, A1 =:= C}, {true, false}) end},
{"04/10 cage", fun cage/2, fun(F, Ms) -> {P, R} = spawn_monitor(fun() -> exit({ok, F()}) end), receive {'DOWN', R, _, _, {ok, V}} -> {ok, V}; {'DOWN', R, _, _, W} -> {crashed, W} after Ms -> exit(P, kill), too_long end end,
 fun(C) -> {C(fun() -> 1 end, 100), C(fun() -> forever(0) end, 30)} =:= {{ok, 1}, too_long} end,
 fun(C) -> T = self(), C(fun() -> spawn(fun() -> spawn(fun() -> T ! {me, self()}, forever(0) end) end), receive never -> ok end end, 50), receive {me, P} -> timer:sleep(5), A = is_process_alive(P), exit(P, kill), is({alive, A}, {alive, false}) end end},
%% 05
{"05/04 death-notice", fun(P, Q) -> R = monitor(process, P), P ! {self(), R, Q}, receive {R, A} -> demonitor(R, [flush]), A; {'DOWN', R, _, _, _} -> gone end end, fun(P, Q) -> case call(P, Q, 1000) of timeout -> gone; A -> A end end,
 fun(C) -> C(server(0, fun(Q, F, S) -> reply(F, Q), S end), hi) =:= hi end, fun(C) -> P = spawn(fun() -> receive _ -> exit(bug) end end), {T, gone} = timer:tc(fun() -> C(P, hi) end), T < 300000 orelse {ms, T div 1000} end},
{"05/08 no-process-needed",
 fun(Run) -> element(1, lists:mapfoldl(fun(_, S) -> {N, S1} = rand:uniform_s(4, S), {lists:nth(N, [open, put, close, look]), S1} end, rand:seed_s(exsss, Run), lists:seq(1, 6))) end,
 fun(_Run) -> case get(seeded) of undefined -> put(seeded, yes), rand:seed(exsss, 1); _ -> ok end, [lists:nth(rand:uniform(4), [open, put, close, look]) || _ <- lists:seq(1, 6)] end,
 fun(Calls) -> lists:any(fun(Run) -> why(fun door/1, Calls(Run)) =/= none end, lists:seq(1, 200)) end,
 fun(Calls) -> All = both([fun() -> lists:last([Calls(R) || R <- lists:seq(1, 17)]) end, fun() -> Calls(17) end]), hd(All) =:= lists:last(All) orelse other_calls end},
{"05/09 smaller-failure",
 fun(F, L) -> shrink(F, L, fun(A, B) -> A =:= B end) end, fun(F, L) -> shrink(F, L, fun(_, _) -> true end) end,
 fun(Sh) -> length(Sh(fun door/1, [look, open, put, look, close, put, look])) < 7 end,
 fun(Sh) -> is(Sh(fun door/1, [look, open, put, look, close, put, look]), [open, close, put]) end},
%% 06
{"06/05 stale-partner", rest_for_one, one_for_one, fun(St) -> with_tree(St, fun() -> call(a, hi, 200) =:= {b_says, hi} end) end,
 fun(St) -> with_tree(St, fun() -> Old = whereis(b), exit(Old, kill), wait_until(fun() -> is_pid(whereis(b)) andalso whereis(b) =/= Old end), timer:sleep(30), is(call(a, hi, 200), {b_says, hi}) end) end},
{"06/09 cut-anywhere", #{write => fun(Es) -> << <<(byte_size(B)):32, (erlang:crc32(B)):32, B/binary>> || E <- Es, B <- [term_to_binary(E)] >> end, read => fun read_log/1},
 #{write => fun(Es) -> term_to_binary(Es) end, read => fun(B) -> binary_to_term(B) end},
 fun(#{write := W, read := R}) -> R(W([a, {b, 2}, "c"])) =:= [a, {b, 2}, "c"] end,
 fun(#{write := W, read := R}) -> Es = [a, {b, 2}, "c"], B = W(Es), lists:all(fun(N) -> lists:prefix(R(binary:part(B, 0, N)), Es) end, lists:seq(0, byte_size(B))) end},
%% 07
{"07/04 too-much-work", fun(N, W) -> T = self(), P = spawn(fun() -> puller(T, W) end), T2 = spawn_link(fun() -> T ! {worker, P}, feeder(N) end), P ! {from, T2} end, fun(N, W) -> T = self(), P = spawn(fun() -> pushed(T, W) end), T ! {worker, P}, spawn_link(fun() -> [P ! {job, I} || I <- lists:seq(1, N)] end) end,
 fun(S) -> S(3, fun(_) -> ok end), [receive {did, I} -> I end || _ <- [1, 2, 3]] =:= [1, 2, 3] end,
 fun(S) -> S(50000, fun(_) -> timer:sleep(1) end), P = receive {worker, X} -> X end, timer:sleep(200), {_, L} = process_info(P, message_queue_len), exit(P, kill), L < 100 orelse L end},
{"07/05 say-no-early", fun(Now, Q) -> case lists:dropwhile(fun(T) -> Now - T > 10 end, Q) of [] -> none; [T | R] -> {T, R} end end, fun(_, []) -> none; (_, [T | R]) -> {T, R} end,
 fun(Next) -> in_time(Next, fun(_) -> 1 end) =:= 300 end, fun(Next) -> in_time(Next, fun(T) when T =< 100 -> 2; (_) -> 1 end) >= 280 orelse in_time(Next, fun(T) when T =< 100 -> 2; (_) -> 1 end) end},
{"07/09 pool", fun pool_pull/3, fun pool_robin/3, fun(Pool) -> lists:sort(Pool([1, 2, 3, 4], fun(X) -> X * 2 end, 2)) =:= [2, 4, 6, 8] end,
 fun(Pool) -> T = self(), spawn(fun() -> Pool([0 | lists:seq(1, 9)], fun(0) -> forever(0); (X) -> T ! {did, X} end, 2) end), timer:sleep(100), is(count_did(), 9) end},
%% 08
{"08/04 did-it-happen",
 fun(Line, Bank) -> Id = make_ref(), again(fun() -> Line(Bank, {pay, Id, 10}) end) end,
 fun(Line, Bank) -> again(fun() -> Line(Bank, {pay, make_ref(), 10}) end) end,
 fun(Pay) -> B = bank(), Pay(lossy(request), B), call(B, paid) =:= 10 end,
 fun(Pay) -> B = bank(), Pay(lossy(answer), B), is(call(B, paid), 10) end},
{"08/06 two-bosses",
 fun() -> server({0, none}, fun(read, F, S = {_, V}) -> reply(F, V), S; ({write, E, V}, F, {E0, _}) when E >= E0 -> reply(F, ok), {E, V}; (_, F, S) -> reply(F, no), S end) end,
 fun() -> server(none, fun(read, F, V) -> reply(F, V), V; ({write, _, V}, F, _) -> reply(F, ok), V end) end,
 fun(Store) -> S = Store(), call(S, {write, 1, a}), call(S, {write, 2, b}), call(S, read) =:= b end,
 fun(Store) -> S = Store(), call(S, {write, 1, a}), call(S, {write, 2, b}), call(S, {write, 1, late}), is(call(S, read), b) end},
{"08/08 two-of-three",
 #{put => fun(Cs, V) -> {N, _} = lists:max(two(Cs, read)), two(Cs, {write, {N + 1, V}}) end, get => fun(Cs) -> element(2, lists:max(two(Cs, read))) end},
 #{put => fun(Cs, V) -> [call(C, {write, {0, V}}) || C <- Cs, C =/= away] end, get => fun(Cs) -> element(2, call(hd([C || C <- Cs, C =/= away]), read)) end},
 fun(#{put := P, get := G}) -> [A, B, C] = copies(), P([A, B, C], old), P([A, B, away], new), {G([A, B, C]), G([away, B, C])} =:= {new, new} end,
 fun(#{put := P, get := G}) -> [A, B, C] = copies(), P([A, B, C], old), P([away, B, C], new), is(G([A, B, away]), new) end}
].

%% ---------------------------------------------------------------- solutions that need more room
frames_new(New, Buf) -> cut(<<Buf/binary, New/binary>>, []).
cut(<<L, F:L/binary, Rest/binary>>, Fs) -> cut(Rest, [F | Fs]);
cut(Rest, Fs) -> {lists:reverse(Fs), Rest}.
frames_old(Chunk, S) -> {frames_all(Chunk, 0), S}.
frames_all(C, I) when I >= byte_size(C) -> [];
frames_all(C, I) -> L = binary:at(C, I), [binary:part(C, I + 1, L) | frames_all(C, I + 1 + L)].
why(F, L) -> try F(L) of _ -> none catch _:R -> {crash, R} end.
shrink(F, L, Same) ->
    Why = why(F, L),
    case [S || I <- lists:seq(1, length(L)), S <- [lists:sublist(L, I - 1) ++ lists:nthtail(I, L)], W <- [why(F, S)], W =/= none, Same(W, Why)] of [] -> L; [S | _] -> shrink(F, S, Same) end.
optimistic(P, G) -> {Ver, V} = call(P, get), N = G(V), case call(P, {put, Ver, N}) of ok -> N; again -> optimistic(P, G) end.
count(M) -> receive M -> 1 + count(M) after 50 -> 0 end.
count_did() -> receive {did, _} -> 1 + count_did() after 50 -> 0 end.
received() -> receive {trace, _, 'receive', _} -> 1 + received() after 0 -> 0 end.
forever(N) -> forever(N + 1).
bounded({put, X}, F, {[], W}) -> reply(F, ok), {[X], W};
bounded({put, X}, F, {Q, W}) -> {Q, W ++ [{F, X}]};
bounded(get, F, {[X], []}) -> reply(F, X), {[], []};
bounded(get, F, {[X], [{G, Y} | W]}) -> reply(F, X), reply(G, ok), {[Y], W}.
%% jobs until nothing is left and nobody is busy
crawl_new(Items, F, N) -> T = self(), Ws = [spawn_link(fun() -> crawler(T, F) end) || _ <- lists:seq(1, N)], R = crawl(Items, [], N, []), [unlink(W) || W <- Ws], [exit(W, kill) || W <- Ws], R.
crawl([], Idle, N, Rs) when length(Idle) =:= N -> Rs;
crawl([I | Is], [W | Ws], N, Rs) -> W ! {do, I}, crawl(Is, Ws, N, Rs);
crawl(Is, Ws, N, Rs) -> receive {idle, W} -> crawl(Is, [W | Ws], N, Rs); {found, R, More} -> crawl(More ++ Is, Ws, N, [R | Rs]) end.
crawler(T, F) -> T ! {idle, self()}, receive {do, I} -> {R, More} = F(I), T ! {found, R, More}, crawler(T, F) end.
crawl_old(Items, F, N) ->
    Q = server(Items, fun(next, G, []) -> reply(G, empty), []; (next, G, [X | Xs]) -> reply(G, {ok, X}), Xs; ({more, M}, G, Xs) -> reply(G, ok), M ++ Xs end), T = self(),
    Ws = [spawn(fun() -> T ! {self(), old_worker(Q, F, [])} end) || _ <- lists:seq(1, N)], lists:append([receive {W, Rs} -> Rs end || W <- Ws]).
old_worker(Q, F, Rs) -> case call(Q, next) of empty -> Rs; {ok, I} -> {R, More} = F(I), call(Q, {more, More}), old_worker(Q, F, [R | Rs]) end.
collect_until(T, L) -> receive done -> lists:reverse(L); M -> collect_until(T, [M | L]) after max(0, T - erlang:monotonic_time(millisecond)) -> timeout end.
collect_each(Ms, L) -> receive done -> lists:reverse(L); M -> collect_each(Ms, [M | L]) after Ms -> timeout end.
%% like a future with a timeout: give up waiting, but leave it running
ask_for(F, Ms) -> T = self(), R = make_ref(), spawn(fun() -> T ! {R, F()} end), receive {R, V} -> V after Ms -> too_long end.
too_long_or(too_long) -> ok.
urgent(T, N) -> receive stop -> T ! {did, N} after 0 -> receive stop -> T ! {did, N}; job -> urgent(T, N + 1) end end.
fifo(T, N) -> receive stop -> T ! {did, N}; job -> fifo(T, N + 1) end.
account_new(B) -> server(B, fun(balance, F, S) -> reply(F, S), S; ({pay, To, N}, {From, R}, S) -> To ! {From, R, {got, N}}, S - N; ({got, N}, F, S) -> reply(F, ok), S + N end).
account_old(B) -> server(B, fun(balance, F, S) -> reply(F, S), S; ({pay, To, N}, F, S) -> ok = call(To, {got, N}), reply(F, ok), S - N; ({got, N}, F, S) -> reply(F, ok), S + N end).
summer(L) -> receive {F, R, {add, N}} -> F ! {R, ok}, summer([N | L]); {F, R, total} -> F ! {R, lists:sum(L)}, summer(L) end.
careful(L) -> receive {F, R, {add, N}} -> F ! {R, ok}, careful([N | L]); {F, R, total} -> F ! {R, try lists:sum(L) catch _:_ -> error end}, careful(L) end.
%% passes messages on to a process, and starts a new one when that dies
keeper(Start) -> spawn(fun() -> keep(Start, spawn_monitor(Start)) end).
keep(Start, {P, R}) -> receive {'DOWN', R, _, _, _} -> keep(Start, spawn_monitor(Start)); M -> P ! M, keep(Start, {P, R}) end.
lock_new(lock, {P, _} = F, free) -> reply(F, ok), held(P, []);
lock_new(unlock, F, free) -> reply(F, ok), free.
held(P, W) -> held(P, monitor(process, P), W).
held(P, M, W) -> receive {F, R, lock} -> held(P, M, W ++ [{F, R}]); {P, R, unlock} -> P ! {R, ok}, demonitor(M, [flush]), next(W); {'DOWN', M, _, _, _} -> next(W) end.
next([]) -> free;
next([{P, _} = F | W]) -> reply(F, ok), held(P, W).
lock_old(lock, F, {free, W}) -> reply(F, ok), {held, W};
lock_old(lock, F, {held, W}) -> {held, W ++ [F]};
lock_old(unlock, F, {held, []}) -> reply(F, ok), {free, []};
lock_old(unlock, F, {held, [G | W]}) -> reply(F, ok), reply(G, ok), {held, W}.
with(L, F) -> ok = call(L, lock), try F() after call(L, unlock) end.
gather([], Vs) -> lists:reverse(Vs);
gather([{_, R} | Ps], Vs) -> receive {'DOWN', R, _, _, {ok, V}} -> gather(Ps, [V | Vs]); {'DOWN', R, _, _, _} -> error end.
kind(R) when is_tuple(R) -> element(1, R);
kind(R) -> R.
boom(F, X) -> try F(X) catch _:R:St -> {R, St} end.
parse_a(X) -> {ok, Y} = {error, X}, {a, Y}.
parse_b(X) -> {ok, Y} = {error, X}, {b, Y}.
%% children inherit the group leader, so everything that the function started can be found
cage(F, Ms) ->
    GL = spawn(fun() -> forward(group_leader()) end),
    {P, R} = spawn_monitor(fun() -> group_leader(GL, self()), exit({ok, F()}) end),
    A = receive {'DOWN', R, _, _, {ok, V}} -> {ok, V}; {'DOWN', R, _, _, W} -> {crashed, W} after Ms -> exit(P, kill), too_long end,
    sweep(GL), exit(GL, kill), A.
sweep(GL) -> case [P || P <- processes(), process_info(P, group_leader) =:= {group_leader, GL}] of [] -> ok; Ps -> [exit(P, kill) || P <- Ps], erlang:yield(), sweep(GL) end.
with_tree(St, F) -> process_flag(trap_exit, true), {ok, S} = supervisor:start_link(?MODULE, St), A = F(), unlink(S), R = monitor(process, S), exit(S, shutdown), receive {'DOWN', R, _, _, _} -> A end.
init(St) -> {ok, {#{strategy => St}, [#{id => b, start => {?MODULE, start_b, []}}, #{id => a, start => {?MODULE, start_a, []}}]}}.
start_b() -> P = spawn_link(fun() -> loop(0, fun(Q, F, S) -> reply(F, {b_says, Q}), S end) end), register(b, P), {ok, P}.
start_a() -> B = whereis(b), P = spawn_link(fun() -> loop(0, fun(Q, F, S) -> reply(F, call(B, Q, 100)), S end) end), register(a, P), {ok, P}.
read_log(<<L:32, C:32, B:L/binary, Rest/binary>>) -> case erlang:crc32(B) of C -> [binary_to_term(B) | read_log(Rest)]; _ -> [] end;
read_log(_) -> [].
puller(T, W) -> receive {from, F} -> puller(T, F, W) end.
puller(T, F, W) -> F ! {next, self()}, receive {job, I} -> W(I), T ! {did, I}, puller(T, F, W) end.
feeder(N) -> [receive {next, P} -> P ! {job, I} end || I <- lists:seq(1, N)].
pushed(T, W) -> receive {job, I} -> W(I), T ! {did, I}, pushed(T, W) end.
%% one answer per tick, and an answer counts if it takes at most 10 ticks. How many count, in the 300 ticks after the rush?
in_time(Next, Arrivals) -> ticks(1, [], Next, Arrivals, 0).
ticks(401, _, _, _, N) -> N;
ticks(T, Q0, Next, Ar, N) -> Q = Q0 ++ lists:duplicate(Ar(T), T), case Next(T, Q) of none -> ticks(T + 1, [], Next, Ar, N); {At, R} -> ticks(T + 1, R, Next, Ar, case T > 100 andalso T - At =< 10 of true -> N + 1; false -> N end) end.
pool_pull(Jobs, F, N) -> T = self(), Ws = [spawn_link(fun() -> pull(T, F) end) || _ <- lists:seq(1, N)], R = give(Jobs, length(Jobs), []), [unlink(W) || W <- Ws], [exit(W, kill) || W <- Ws], R.
pull(T, F) -> T ! {next, self()}, receive {job, J} -> T ! {result, F(J)}, pull(T, F) end.
give(_, 0, Rs) -> Rs;
give([J | Js], N, Rs) -> receive {next, W} -> W ! {job, J}, give(Js, N, Rs); {result, R} -> give([J | Js], N - 1, [R | Rs]) end;
give([], N, Rs) -> receive {result, R} -> give([], N - 1, [R | Rs]) end.
pool_robin(Jobs, F, N) -> T = self(), Ws = list_to_tuple([spawn_link(fun() -> robin(T, F) end) || _ <- lists:seq(1, N)]), [element(I rem N + 1, Ws) ! {job, J} || {I, J} <- lists:enumerate(0, Jobs)], [receive {result, R} -> R end || _ <- Jobs].
robin(T, F) -> receive {job, J} -> T ! {result, F(J)}, robin(T, F) end.

%% ---------------------------------------------------------------- 01, 05 and 08
flags(S, {hello, N}) -> S#{ready := true, name => N};
flags(S = #{ready := true, name := N, said := L}, {say, T}) -> S#{said := [{N, T} | L]};
flags(S, bye) -> S#{ready := false, closed := true}.
said({closed, L}) -> L; said(#{said := L}) -> L.
%% A withdrawal is refused if there isn't enough, so a change in the past changes what comes after it.
balance(Es) -> lists:foldl(fun({in, N}, B) -> B + N; ({out, N}, B) when N =< B -> B - N; (_, B) -> B end, 0, Es).
%% It has two bugs: one shows at once, and the other takes three calls.
door(Calls) -> lists:foldl(fun(open, _) -> open; (look, S) -> S; (close, open) -> closed; (close, S) -> S; (put, open) -> open; (put, closed) -> error(put_after_close); (put, new) -> error(never_opened) end, new, Calls).
bank() -> server({#{}, 0}, fun(paid, F, S = {_, N}) -> reply(F, N), S; ({pay, Id, _}, F, S = {Seen, _}) when is_map_key(Id, Seen) -> reply(F, ok), S; ({pay, Id, X}, F, {Seen, N}) -> reply(F, ok), {Seen#{Id => x}, N + X} end).
%% It loses the first request, or the first answer.
lossy(What) -> fun(P, Q) -> case {put(lost, yes), What} of {undefined, request} -> timeout; {undefined, answer} -> call(P, Q), timeout; _ -> call(P, Q) end end.
again(F) -> case F() of timeout -> again(F); A -> A end.
copies() -> [server({0, none}, fun(read, F, S) -> reply(F, S), S; ({write, V}, F, _) -> reply(F, ok), V end) || _ <- [1, 2, 3]].
two(Cs, Q) -> As = [call(C, Q) || C <- Cs, C =/= away], true = length(As) >= 2, As.
