-module(habits2).
%% The other exercises of ../ASPECTS.md, tested like the ones in habits.erl: each is solved the Erlang
%% way, and the way that an experienced C or Java developer would. One test must accept the first and
%% reject the second, which still has to pass the ordinary question. In this folder, with OTP 29.2.1:
%%   erlc +debug_info -o /tmp target.erl habits.erl habits2.erl && erl -noshell -pa /tmp -s habits2
%% Time decides nothing here, except that an answer which takes a second doesn't come.
-compile([export_all, nowarn_export_all]).
-import(habits, [is/2, call/2, reply/2, server/2, wait_until/1, both/1, frames_new/2, shrink/3]).

start() ->
    logger:set_primary_config(level, none),
    engine(1), engine(2),
    Rs = [habits:check(E) || E <- exercises()],
    io:format("~n~b of ~b: the new way passes, and the old way answers only the ordinary question~n", [length([1 || true <- Rs]), length(Rs)]),
    io:format("dropped: 02/09 primes-on-demand. One loop with trial division answers both questions: ~0p~n", [dropped()]),
    halt(case lists:all(fun(R) -> R end, Rs) of true -> 0; false -> 1 end).

exercises() -> [
%% 01
{"01/04 nobody-planned-for-this", fun(Es) -> total(Es, 0) end,
 fun(Es) -> lists:foldl(fun({in, N}, B) -> B + N; ({out, N}, B) -> B - N; (E, B) -> logger:warning("skipped ~p", [E]), B end, 0, Es) end,
 fun(T) -> T([{in, 100}, {out, 30}]) =:= 70 end,
 fun(T) -> try T([{in, 100}, {transfer, 5}, {out, 30}]) of X -> {went_on, X}
           catch _:Why:Where -> string:find(io_lib:format("~p", [{Why, Where}]), "{transfer,5}") =/= nomatch end end},
{"01/05 missing-or-broken",
 fun(K, T) -> case lists:keyfind(K, 1, T) of {K, V} -> {ok, V}; false -> missing end end,
 fun(K, T) -> try {K, V} = lists:keyfind(K, 1, T), {ok, V} catch _:_ -> missing end end,
 fun(Get) -> T = [{ann, 1}, {bob, 2}], {Get(bob, T), Get(cat, T)} =:= {{ok, 2}, missing} end,
 fun(Get) -> try Get(bob, {error, disk_failure}) of X -> X catch _:_ -> true end end},
%% 02
{"02/09 two-walks-at-once", fun walk_both/2, fun(A, B) -> collect(A) =:= collect(B) end,
 fun(Same) -> {Same(walk([a, [b, c]]), walk([[a, b], [[], c]])), Same(walk([a, [b, c]]), walk([a, b]))} =:= {true, false} end,
 fun(Same) -> is(within(fun() -> Same(endless(1), endless(2)) end, 1000), false) end},
%% 03
{"03/04 all-at-once", fun(Fs) -> both(Fs) end, fun(Fs) -> [F() || F <- Fs] end,
 fun(All) -> All([fun() -> 1 end, fun() -> 2 end, fun() -> 3 end]) =:= [1, 2, 3] end,
 fun(All) -> G = gate(), is(within(fun() -> All([fun() -> wait(G), first end, fun() -> open(G), second end]) end, 1000), [first, second]) end},
{"03/06 an-hour-in-a-millisecond",
 #{start => fun() -> spawn_link(fun() -> clock(0, []) end) end, remind => fun(C, S, M) -> call(C, {remind, S, self(), M}) end, pass => fun(C, S) -> call(C, {pass, S}) end},
 #{start => fun() -> real end, remind => fun(real, S, M) -> erlang:send_after(round(S * 1000), self(), M) end, pass => fun(real, S) -> timer:sleep(round(S * 1000)) end},
 fun(#{start := St, remind := R, pass := P}) -> C = St(), R(C, 0.01, tea), P(C, 0.02), receive tea -> true end end,
 fun(#{start := St, remind := R, pass := P}) -> is(within(fun() -> C = St(), R(C, 3600, hour), R(C, 60, minute), P(C, 7200), [receive M -> M end || _ <- [1, 2]] end, 1000), [minute, hour]) end},
{"03/10 conversation",
 #{start => fun(Check) -> Check end, connect => fun(Check) -> Me = self(), spawn_link(fun() -> conversation(Me, Check) end) end},
 #{start => fun(Check) -> spawn_link(fun() -> one_loop(Check, #{}) end) end, connect => fun(P) -> P ! {connect, self()}, P end},
 fun(#{start := St, connect := Co}) -> S = St(fun(N, P) -> {N, P} =:= {"ann", "pw"} end), {log_in(Co(S), "ann", "pw"), log_in(Co(S), "ann", "no")} =:= {"welcome, ann", "no"} end,
 fun(#{start := St, connect := Co}) -> G = gate(), T = self(), S = St(fun("ann", _) -> T ! ann_is_checked, wait(G), true; (_, _) -> true end),
     spawn_link(fun() -> log_in(Co(S), "ann", "pw") end), receive ann_is_checked -> ok end, is(within(fun() -> log_in(Co(S), "bob", "pw") end, 1000), "welcome, bob") end},
%% 04
{"04/08 first-good-answer", fun first_good/1, fun one_by_one/1,
 fun(First) -> First([fun() -> error(down) end, fun() -> 5 end]) =:= 5 end,
 fun(First) -> T = self(), G = gate(), Hangs = fun() -> T ! {hangs, self()}, open(G), receive never -> ok end end,
     A = within(fun() -> First([Hangs, fun() -> error(down) end, fun() -> wait(G), good end]) end, 1000), receive {hangs, P} -> is({A, {still_runs, is_process_alive(P)}}, {good, {still_runs, false}}) end end},
%% 05
{"05/05 back-to-before", fun(S, H) -> spawn(fun() -> safe_loop(S, H) end) end, fun(S, H) -> spawn(fun() -> plain_loop(S, H) end) end,
 fun(St) -> H = fun({share, N}, S) -> try {S div N, S} catch _:_ -> {cant, S} end; ({add, N}, S) -> {ok, S + N} end, P = St(6, H), {mcall(P, {share, 0}), mcall(P, {add, 4}), mcall(P, {share, 2})} =:= {cant, ok, 5} end,
 fun(St) -> H = fun({share, N}, S) -> {S div N, S}; ({add, N}, S) -> {ok, S + N} end, P = St(6, H), {First, _} = mcall(P, {share, 0}), Then = mcall(P, {add, 4}), is({First, Then, mcall(P, {share, 2})}, {crashed, ok, 5}) end},
{"05/06 swap-the-rules",
 #{start => fun(S, H) -> spawn(fun() -> safe_loop(S, H) end) end, swap => fun(P, H) -> ok = mcall(P, {swap, H}), P end},
 #{start => fun(S, H) -> spawn(fun() -> plain_loop(S, H) end) end, swap => fun(P, H) -> S = mcall(P, stop), spawn(fun() -> plain_loop(S, H) end) end},
 fun(#{start := St, swap := Sw}) -> P = St(0, by(1)), mcall(P, more), P1 = Sw(P, by(10)), mcall(P1, more) =:= 11 end,
 fun(#{start := St, swap := Sw}) -> P = St(0, by(1)), Other = fun() -> mcall(P, more) end, 1 = Other(), Sw(P, by(10)), is(Other(), 11) end},
{"05/07 not-now",
 fun() -> {ok, P} = gen_statem:start_link(?MODULE, door, []), P end, fun() -> spawn_link(fun() -> flags(#{greeted => false, ready => false, pending => [], got => []}) end) end,
 fun(St) -> P = St(), [P ! E || E <- [hello, {data, 1}, login, {data, 2}]], got(P, [1, 2]) end,
 fun(St) -> P = St(), [P ! E || E <- [{data, 1}, login, {data, 2}, hello]], got(P, [1, 2]) end},
{"05/10 relay", fun relay/1, fun event_loop/1,
 fun(St) -> Port = St(fun("/time") -> "noon" end), [A, B, C] = [join(Port) || _ <- [1, 2, 3]], ok = gen_tcp:send(C, <<9, "hal">>),
     say(A, "hi"), say(A, "/time"), {hear(B), hear(A)} =:= {"hi", "noon"} end,
 fun(St) -> T = self(), Port = St(fun("/crash") -> error(a_bug); ("/forever") -> T ! it_runs, receive never -> ok end end), [A, B, C, D] = [join(Port) || _ <- [1, 2, 3, 4]],
     say(C, "/crash"), closed = hear(C), say(D, "/forever"), receive it_runs -> ok end, say(A, "hi"), is(hear(B), "hi") end},
%% 06
{"06/04 your-own-supervisor", fun keep_alive/2, fun(Name, Body) -> spawn(fun() -> register(Name, self()), catches(Body) end) end,
 fun(Keep) -> N = name(), Keep(N, fun echo/0), hi = by_name(N, hi), N ! crash, by_name(N, hi) =:= hi end,
 fun(Keep) -> N = name(), Keep(N, fun echo/0), hi = by_name(N, hi), exit(whereis(N), kill), is(within(fun() -> by_name(N, hi) end, 1000), hi) end},
{"06/06 know-when-to-quit", fun(Body, Now) -> spawn(fun() -> process_flag(trap_exit, true), at_most(Body, Now, []) end) end,
 fun(Body, _) -> spawn(fun() -> process_flag(trap_exit, true), forever(Body) end) end,
 fun(Keep) -> T = self(), C = server(0, fun(now, F, S) -> reply(F, S), S; (crash, F, S) -> reply(F, S + 3600), S + 3600 end),
     Keep(fun() -> case call(C, now) of N when N < 36000 -> call(C, crash), error(once_an_hour); _ -> T ! it_works, receive never -> ok end end end, fun() -> call(C, now) end), receive it_works -> true end end,
 fun(Keep) -> C = counters:new(1, []), P = Keep(fun() -> counters:add(C, 1, 1), error(bad_config) end, fun() -> 0 end), R = monitor(process, P),
     receive {'DOWN', R, _, _, _} -> true after 1000 -> exit(P, kill), {nobody_knows, still_trying, counters:get(C, 1) > 50} end end},
{"06/07 survivors", fun(Name) -> K = keeper(), keep_alive(Name, fun() -> writes_through(K) end) end, fun(Name) -> K = keeper(), keep_alive(Name, fun() -> put(n, call(K, get)), try saves_at_the_end() after call(K, {set, get(n)}) end end) end,
 fun(St) -> N = name(), St(N), by_name(N, more), by_name(N, more), N ! crash, by_name(N, total) =:= 2 end,
 fun(St) -> N = name(), St(N), by_name(N, more), by_name(N, more), exit(whereis(N), kill), is(by_name(N, total), 2) end},
{"06/08 poison-job", fun three_tries/2, fun back_in_the_queue/2,
 fun(Run) -> C = counters:new(1, []), Run(lists:seq(1, 100), fun(7) -> counters:add(C, 1, 1), case counters:get(C, 1) of 1 -> error(just_once); _ -> ok end; (_) -> ok end) =:= {100, []} end,
 fun(Run) -> C = counters:new(1, []), A = within(fun() -> Run(lists:seq(1, 100), fun(7) -> counters:add(C, 1, 1), error(every_time); (_) -> ok end) end, 1000),
     is({A, {many_tries, counters:get(C, 1) > 50}}, {{99, [7]}, {many_tries, false}}) end},
{"06/10 kill-everything", fun(Sys) -> at_every_step(Sys, 1) end, fun(Sys) -> lists:max([killed(Sys, at_the_start), killed(Sys, at_the_end)]) end,
 fun(Monkey) -> {Monkey(one_write()), kind(Monkey(keeps_the_lock()))} =:= {holds, broken} end,
 fun(Monkey) -> {holds, M} = {Monkey(one_write()), Monkey(two_writes())}, is(kind(M), broken) end},
%% 07
{"07/06 find-the-sick-one", fun look_inside/1, fun ping_everyone/1,
 fun(Sick) -> Loops = spawn_link(fun L() -> L() end), Ps = healthy(500) ++ [Loops | healthy(499)], [P || {P, _} <- Sick(Ps)] =:= [Loops] end,
 fun(Sick) -> Leaks = healthy_but_keeps(3000000), {A, B} = wait_for_each_other(), Names = #{Leaks => c, A => a, B => b},
     Found = [{maps:get(P, Names, healthy), case W of {waits_for, Q} -> {waits_for, maps:get(Q, Names)}; _ -> W end} || {P, W} <- Sick(healthy(500) ++ [Leaks, B | healthy(496)] ++ [A])],
     is(lists:sort(Found), [{a, {waits_for, b}}, {b, {waits_for, a}}, {c, leaks}]) end},
{"07/07 change-the-engine",
 fun(P) -> ok = sys:suspend(P), load(2), ok = sys:change_code(P, engine, 1, []), ok = sys:resume(P), P end,
 fun(P) -> S = sys:get_state(P), unlink(P), gen_server:stop(P), load(2), {ok, P1} = gen_server:start_link(engine, 0, []), sys:replace_state(P1, fun(_) -> {S, []} end), P1 end,
 fun(Up) -> load(1), {ok, P} = gen_server:start_link(engine, 0, []), 1 = gen_server:call(P, more), P1 = Up(P), gen_server:call(P1, more) =:= {two, 2} end,
 fun(Up) -> load(1), {ok, P} = gen_server:start_link(engine, 0, []), R = monitor(process, P), 1 = gen_server:call(P, more), Up(P),
     receive {'DOWN', R, _, _, _} -> disconnected after 0 -> is(gen_server:call(P, more), {two, 2}) end end},
{"07/08 watch-from-outside", fun traced/1, fun covered/1,
 fun(Reached) -> Reached(fun() -> target:parse(<<"A!">>) end) =:= [a, deep, parse] end,
 fun(Reached) -> G1 = meeting(2), G2 = meeting(2), One = fun(I) -> fun() -> Reached(fun() -> wait(G1), target:parse(I), wait(G2) end) end end, is(both([One(<<"A!">>), One(<<"Bx">>)]), [[a, deep, parse], [b, parse]]) end},
{"07/10 flight-recorder", fun(P) -> recorder(P, fun(Ms) -> shrink(fun habits:door/1, Ms, fun(A, B) -> A =:= B end) end) end, fun(P) -> recorder(P, fun(Ms) -> lists:nthtail(max(0, length(Ms) - 3), Ms) end) end,
 fun(Rec) -> Story = crash_story(Rec, [look, look, put]), is(habits:why(fun habits:door/1, Story), habits:why(fun habits:door/1, [put])) end,
 fun(Rec) -> is(crash_story(Rec, [look, open, put, look, close, look, put]), [open, close, put]) end},
%% 08
{"08/05 bad-line", fun numbered/2, fun just_send/2,
 fun(Tr) -> Tr(line(good), [1, 2, 3, 4, 5]) =:= [1, 2, 3, 4, 5] end, fun(Tr) -> L = lists:seq(1, 12), is(Tr(line(bad), L), L) end},
{"08/07 apart-and-together",
 #{new => fun() -> #{} end, visit => fun(Node, C) -> maps:update_with(Node, fun(N) -> N + 1 end, 1, C) end, merge => fun(A, B) -> maps:merge_with(fun(_, X, Y) -> max(X, Y) end, A, B) end, value => fun(C) -> lists:sum(maps:values(C)) end},
 #{new => fun() -> 0 end, visit => fun(_, C) -> C + 1 end, merge => fun(A, B) -> A + B end, value => fun(C) -> C end},
 fun(I = #{merge := M, value := V}) -> {A, B} = apart(I), {V(M(A, B)), V(M(B, A))} =:= {5, 5} end, fun(I = #{merge := M, value := V}) -> {A, B} = apart(I), is(V(M(M(A, B), M(B, A))), 5) end},
{"08/09 bad-network", fun(Prot) -> first_broken(Prot, 1) end, fun(Prot) -> verdict(Prot, deliver(Prot, fun([M | Ms]) -> {deliver, M, Ms} end), all_delivered) end,
 fun(Find) -> {Find(waits_for_the_copy()), kind(Find(never_copies()))} =:= {holds, broken} end,
 fun(Find) -> {holds, F} = {Find(waits_for_the_copy()), Find(says_done_too_soon())}, is(kind(F), broken) end},
{"08/10 spare-machine", fun(Spare) -> first(Spare, [], copy_first) end, fun(Spare) -> first(Spare, [], copy_every_second) end,
 fun(St) -> S = spare(), F = St(S), done = mcall(F, {write, a}), mcall(F, a_second_passes), exit(F, kill), call(S, get) =:= [a] end,
 fun(St) -> S = spare(), F = St(S), done = mcall(F, {write, a}), exit(F, kill), is(call(S, get), [a]) end}
].

%% ---------------------------------------------------------------- helpers
%% Run it in a process of its own, which is stopped if it takes too long or too much memory.
within(F, Ms) ->
    {P, R} = spawn_opt(fun() -> exit({answer, F()}) end, [monitor, {max_heap_size, #{size => 20000000, kill => true, error_logger => false}}]),
    receive {'DOWN', R, _, _, {answer, A}} -> A; {'DOWN', R, _, _, killed} -> out_of_memory; {'DOWN', R, _, _, W} -> {crashed, W} after Ms -> exit(P, kill), receive {'DOWN', R, _, _, _} -> too_long end end.
gate() -> spawn_link(fun() -> receive open -> opened() end end).
opened() -> receive {wait, P, R} -> P ! {R, go}, opened(); open -> opened() end.
open(G) -> G ! open.
wait(G) -> R = make_ref(), G ! {wait, self(), R}, receive {R, go} -> ok end.
meeting(N) -> spawn(fun() -> Ws = [receive {wait, P, R} -> {P, R} end || _ <- lists:seq(1, N)], [P ! {R, go} || {P, R} <- Ws] end).
%% A call that doesn't wait for the dead.
mcall(P, Q) -> R = monitor(process, P), P ! {self(), R, Q}, receive {R, A} -> demonitor(R, [flush]), A; {'DOWN', R, _, _, Why} -> {died, Why} end.
name() -> list_to_atom("name" ++ integer_to_list(erlang:unique_integer([positive]))).
%% Ask whoever has this name, and again if it died meanwhile.
by_name(N, Q) -> case whereis(N) of undefined -> timer:sleep(1), by_name(N, Q); P -> case mcall(P, Q) of {died, _} -> by_name(N, Q); A -> A end end.
kind({K, _}) -> K; kind(K) -> K.

%% ---------------------------------------------------------------- 01 and 02
total([], B) -> B;
total([{in, N} | Es], B) -> total(Es, B + N);
total([{out, N} | Es], B) -> total(Es, B - N).
%% A walk is given: it calls a function for each leaf. It can't be stopped halfway, and nobody can change it.
walk(Tree) -> fun(Visit) -> visit(Tree, Visit) end.
visit(L, V) when is_list(L) -> [visit(T, V) || T <- L], ok;
visit(Leaf, V) -> V(Leaf).
endless(Third) -> fun(Visit) -> Visit(a), Visit(b), Visit(Third), (fun F() -> Visit(more), F() end)() end.
collect(Walk) -> R = make_ref(), put(R, []), Walk(fun(X) -> put(R, [X | get(R)]) end), lists:reverse(erase(R)).
walk_both(A, B) -> Ps = [spawn(fun() -> W(fun(X) -> receive {next, P} -> P ! {self(), {leaf, X}} end end), receive {next, P} -> P ! {self(), done} end end) || W <- [A, B]], Same = same(Ps), [exit(P, kill) || P <- Ps], Same.
same(Ps) -> [P ! {next, self()} || P <- Ps], case [receive {P, X} -> X end || P <- Ps] of [done, done] -> true; [X, X] -> same(Ps); _ -> false end.

dropped() ->
    St = fun() -> server(1, fun(next, F, N) -> P = next_prime(N + 1), reply(F, P), P end) end, P1 = St(), P2 = St(),
    [[call(P1, next) || _ <- [1, 2, 3, 4, 5]] =:= [2, 3, 5, 7, 11], lists:last([call(P2, next) || _ <- lists:seq(1, 2000)]) =:= 17389].
next_prime(N) -> case prime(N, 2) of true -> N; false -> next_prime(N + 1) end.
prime(N, D) when D * D > N -> true; prime(N, D) -> N rem D =/= 0 andalso prime(N, D + 1).

%% ---------------------------------------------------------------- 03 and 04
clock(Now, Rs) ->
    receive {F, R, {remind, S, P, M}} -> F ! {R, ok}, clock(Now, [{Now + S, P, M} | Rs]);
        {F, R, {pass, S}} -> {Due, Later} = lists:partition(fun({At, _, _}) -> At =< Now + S end, lists:sort(Rs)), [P ! M || {_, P, M} <- Due], F ! {R, ok}, clock(Now + S, Later) end.
conversation(Client, Check) ->
    Name = ask_client(Client, "name?"), Password = ask_client(Client, "password?"),
    case Check(Name, Password) of true -> Client ! {hear, "welcome, " ++ Name}; false -> Client ! {hear, "no"} end.
ask_client(C, Q) -> C ! {hear, Q}, receive {line, C, T} -> T end.
one_loop(Check, T) ->
    receive {connect, C} -> C ! {hear, "name?"}, one_loop(Check, T#{C => wants_name});
        {line, C, Text} -> case T of
            #{C := wants_name} -> C ! {hear, "password?"}, one_loop(Check, T#{C => {wants_password, Text}});
            #{C := {wants_password, N}} -> C ! {hear, case Check(N, Text) of true -> "welcome, " ++ N; false -> "no" end}, one_loop(Check, maps:remove(C, T)) end end.
log_in(P, Name, Password) -> "name?" = heard(), P ! {line, self(), Name}, "password?" = heard(), P ! {line, self(), Password}, heard().
heard() -> receive {hear, X} -> X end.
first_good(Fs) -> Ps = [spawn_monitor(fun() -> exit({good, F()}) end) || F <- Fs], A = take_good(Ps), [exit(P, kill) || {P, _} <- Ps], [receive {'DOWN', R, _, _, _} -> ok after 0 -> demonitor(R, [flush]), wait_until(fun() -> not is_process_alive(P) end) end || {P, R} <- Ps], A.
take_good([]) -> nobody;
take_good(Ps) -> receive {'DOWN', _, process, _, {good, V}} -> V; {'DOWN', R, process, P, _} -> take_good(Ps -- [{P, R}]) end.
one_by_one([]) -> nobody;
one_by_one([F | Fs]) -> try F() catch _:_ -> one_by_one(Fs) end.

%% ---------------------------------------------------------------- 05
safe_loop(S, H) ->
    receive {F, R, {swap, H1}} -> F ! {R, ok}, safe_loop(S, H1);
        {F, R, Q} -> try H(Q, S) of {A, S1} -> F ! {R, A}, safe_loop(S1, H) catch _:Why -> F ! {R, {crashed, Why}}, safe_loop(S, H) end end.
plain_loop(S, H) -> receive {F, R, stop} -> F ! {R, S}; {F, R, Q} -> {A, S1} = H(Q, S), F ! {R, A}, plain_loop(S1, H) end.
by(N) -> fun(more, S) -> {S + N, S + N} end.
%% What comes too early stays in the mailbox until the state changes.
init(door) -> {ok, closed, []};
init(_) -> ignore.
callback_mode() -> state_functions.
closed(info, hello, D) -> {next_state, greeted, D}; closed(info, {got, P}, D) -> tell(P, D); closed(info, _, _) -> {keep_state_and_data, postpone}.
greeted(info, login, D) -> {next_state, ready, D}; greeted(info, {got, P}, D) -> tell(P, D); greeted(info, _, _) -> {keep_state_and_data, postpone}.
ready(info, {data, X}, D) -> {keep_state, [X | D]}; ready(info, {got, P}, D) -> tell(P, D).
tell(P, D) -> P ! {got, lists:reverse(D)}, keep_state_and_data.
%% Flags, and a buffer for data that comes before the login.
flags(S = #{greeted := G, ready := Rd, pending := Pe, got := Got}) ->
    receive hello -> flags(S#{greeted := true}); login when G -> flags(S#{ready := true, pending := [], got := Got ++ Pe}); login -> flags(S);
        {data, X} when Rd -> flags(S#{got := Got ++ [X]}); {data, X} -> flags(S#{pending := Pe ++ [X]}); {got, P} -> P ! {got, Got}, flags(S) end.
got(P, Want) -> P ! {got, self()}, receive {got, X} -> is(X, Want) end.

relay(Handler) ->
    Room = spawn_link(fun() -> room([]) end), listen(fun() -> conn(Room, Handler) end).
listen(NewOwner) ->
    T = self(), spawn_link(fun() -> {ok, L} = gen_tcp:listen(0, [binary, {active, false}, {ip, {127, 0, 0, 1}}]), T ! {port, element(2, inet:port(L))}, accept(L, NewOwner) end), receive {port, P} -> P end.
accept(L, NewOwner) -> {ok, S} = gen_tcp:accept(L), P = case NewOwner of F when is_function(F) -> spawn(F); _ -> NewOwner end, ok = gen_tcp:controlling_process(S, P), P ! {yours, S}, accept(L, NewOwner).
room(Ms) -> receive {join, P} -> monitor(process, P), P ! joined, room([P | Ms]); {say, P, T} -> [M ! {say, T} || M <- Ms, M =/= P], room(Ms); {'DOWN', _, _, P, _} -> room(Ms -- [P]) end.
conn(Room, H) -> S = receive {yours, X} -> X end, Room ! {join, self()}, receive joined -> ok end, say(S, "welcome"), ok = inet:setopts(S, [{active, true}]), conn(S, <<>>, Room, H).
conn(S, Buf, Room, H) ->
    receive {tcp, S, D} -> {Fs, Rest} = frames_new(D, Buf), [case binary_to_list(F) of "/" ++ _ = C -> say(S, H(C)); T -> Room ! {say, self(), T} end || F <- Fs], conn(S, Rest, Room, H);
        {say, T} -> say(S, T), conn(S, Buf, Room, H); {tcp_closed, S} -> bye end.
%% One loop for everybody, as with select() or epoll: a buffer for each socket, and no error gets out.
event_loop(H) -> P = spawn_link(fun() -> events(#{}, H) end), listen(P).
events(Bufs, H) ->
    receive {yours, S} -> say(S, "welcome"), ok = inet:setopts(S, [{active, true}]), events(Bufs#{S => <<>>}, H); {tcp_closed, S} -> events(maps:remove(S, Bufs), H);
        {tcp, S, D} -> try {Fs, Rest} = frames_new(D, maps:get(S, Bufs)), [case binary_to_list(F) of "/" ++ _ = C -> say(S, H(C)); T -> [say(O, T) || O <- maps:keys(Bufs), O =/= S] end || F <- Fs], Rest of Rest1 -> events(Bufs#{S := Rest1}, H)
                       catch _:_ -> gen_tcp:close(S), events(maps:remove(S, Bufs), H) end end.
join(Port) -> {ok, S} = gen_tcp:connect({127, 0, 0, 1}, Port, [binary, {active, false}]), "welcome" = hear(S), S.
say(S, T) -> B = list_to_binary(T), ok = gen_tcp:send(S, <<(byte_size(B)), B/binary>>).
hear(S) -> case gen_tcp:recv(S, 1, 1000) of {ok, <<L>>} -> {ok, B} = gen_tcp:recv(S, L, 1000), binary_to_list(B); {error, E} -> E end.

%% ---------------------------------------------------------------- 06
keep_alive(Name, Body) -> spawn(fun() -> process_flag(trap_exit, true), again(Name, Body) end).
again(Name, Body) -> P = spawn_link(fun() -> register(Name, self()), Body() end), receive {'EXIT', P, _} -> again(Name, Body) end.
catches(Body) -> try Body() catch _:_ -> ok end, catches(Body).
echo() -> receive crash -> error(a_bug); {F, R, X} -> F ! {R, X}, echo() end.
%% More than three crashes in five seconds aren't bad luck.
at_most(Body, Now, Old) ->
    P = spawn_link(Body), receive {'EXIT', P, Why} -> T = Now(), Recent = [X || X <- [T | Old], T - X < 5], case length(Recent) > 3 of true -> exit({gave_up, Why}); false -> at_most(Body, Now, Recent) end end.
forever(Body) -> P = spawn_link(Body), receive {'EXIT', P, _} -> timer:sleep(1), forever(Body) end.
keeper() -> server(0, fun(get, F, S) -> reply(F, S), S; (more, F, S) -> reply(F, S + 1), S + 1; ({set, V}, F, _) -> reply(F, ok), V end).
writes_through(K) -> receive crash -> error(a_bug); {F, R, more} -> F ! {R, call(K, more)}, writes_through(K); {F, R, total} -> F ! {R, call(K, get)}, writes_through(K) end.
saves_at_the_end() -> receive crash -> error(a_bug); {F, R, more} -> put(n, get(n) + 1), F ! {R, get(n)}, saves_at_the_end(); {F, R, total} -> F ! {R, get(n)}, saves_at_the_end() end.
tried(W, J) -> {P, R} = spawn_monitor(fun() -> W(J) end), receive {'DOWN', R, _, P, normal} -> ok; {'DOWN', R, _, P, _} -> crashed end.
three_tries(Js, W) -> Bad = [J || J <- Js, not lists:any(fun(_) -> tried(W, J) =:= ok end, [1, 2, 3])], {length(Js) - length(Bad), Bad}.
back_in_the_queue(Js, W) -> again_later(queue:from_list(Js), W, 0).
again_later(Q, W, N) -> case queue:out(Q) of {empty, _} -> {N, []}; {{value, J}, Q1} -> case tried(W, J) of ok -> again_later(Q1, W, N + 1); crashed -> again_later(queue:in(J, Q1), W, N) end end.

%% A system moves 10 from a to b. It calls Step between any two things that it does, and is started again if it dies.
store() -> server(#{a => 100, b => 0, state => new}, fun(get, F, S) -> reply(F, S), S; ({put, M}, F, S) -> reply(F, ok), maps:merge(S, M) end).
one_write() -> fun(St, Step) -> Step(), #{a := A, b := B, state := X} = call(St, get), Step(), case X of new -> call(St, {put, #{a => A - 10, b => B + 10, state => done}}); done -> ok end, Step() end.
two_writes() -> fun(St, Step) -> Step(), #{a := A, b := B, state := X} = call(St, get), case X of new -> call(St, {put, #{a => A - 10}}), Step(), call(St, {put, #{b => B + 10, state => done}}); done -> ok end, Step() end.
keeps_the_lock() -> fun(St, Step) -> #{a := A, b := B, state := new} = call(St, get), call(St, {put, #{state => locked}}), Step(), call(St, {put, #{a => A - 10, b => B + 10}}), Step(), call(St, {put, #{state => done}}) end.
%% Kill it at step K, start it again, and look at the promise: 10 were moved, once.
killed(Sys, K) ->
    St = store(), Step = fun() -> N = case get(steps) of undefined -> 1; X -> X + 1 end, put(steps, N), case K of N -> exit(self(), kill); at_the_start when N =:= 1 -> exit(self(), kill); _ -> ok end end,
    First = run(Sys, St, Step), First =:= killed orelse run(Sys, St, fun() -> ok end), case {First, K} of {killed, _} -> run(Sys, St, fun() -> ok end); _ -> ok end,
    case {First, call(St, get)} of {normal, _} when is_integer(K) -> no_such_step; {_, #{a := 90, b := 10}} -> holds; _ -> {broken, K} end.
run(Sys, St, Step) -> {P, R} = spawn_monitor(fun() -> Sys(St, Step) end), receive {'DOWN', R, _, P, W} -> W end.
at_every_step(Sys, K) -> case killed(Sys, K) of no_such_step -> holds; holds -> at_every_step(Sys, K + 1); Bad -> Bad end.

%% ---------------------------------------------------------------- 07
healthy(N) -> [spawn_link(fun() -> answers([]) end) || _ <- lists:seq(1, N)].
answers(Keeps) -> receive {F, R, ping} -> F ! {R, pong}, answers(Keeps) end.
healthy_but_keeps(N) -> T = self(), P = spawn_link(fun() -> L = lists:seq(1, N), T ! full, answers(L) end), receive full -> P end.
%% Each asks the other, and answers nothing until it has an answer itself.
wait_for_each_other() ->
    [A, B] = Ps = [spawn_link(fun() -> Q = receive {ask, X} -> X end, mcall(Q, something), answers([]) end) || _ <- [1, 2]], A ! {ask, B}, B ! {ask, A},
    wait_until(fun() -> lists:all(fun(P) -> process_info(P, monitors) =/= {monitors, []} end, Ps) end), {A, B}.
look_inside(Ps) ->
    Busy = fun(P) -> lists:member(element(2, process_info(P, status)), [running, runnable]) end, Reds = fun(P) -> element(2, process_info(P, reductions)) end, Mem = [{P, element(2, process_info(P, memory))} || P <- Ps],
    Typical = lists:nth(length(Ps) div 2, lists:sort([M || {_, M} <- Mem])), Before = [{P, Reds(P)} || P <- Ps, Busy(P)], erlang:yield(), timer:sleep(20),
    On = fun(P) -> case process_info(P, [status, monitors]) of [{status, waiting}, {monitors, [{process, Q}]}] -> Q; _ -> none end end,
    [{P, loops} || {P, R} <- Before, Busy(P), Reds(P) > R] ++ [{P, leaks} || {P, M} <- Mem, M > 100 * Typical] ++ [{P, {waits_for, Q}} || P <- Ps, Q <- [On(P)], Q =/= none, On(Q) =:= P].
ping_everyone(Ps) -> Rs = [{P, begin R = make_ref(), P ! {self(), R, ping}, R end} || P <- Ps], erlang:send_after(1000, self(), time_is_up), silent(maps:from_list([{R, P} || {P, R} <- Rs])).
silent(Left) when map_size(Left) =:= 0 -> [];
silent(Left) -> receive time_is_up -> [{P, no_answer} || P <- maps:values(Left)]; {R, pong} -> silent(maps:remove(R, Left)) end.

load(V) -> code:purge(engine), {module, _} = code:load_binary(engine, "engine", persistent_term:get({engine, V})).
engine(V) ->
    Src = case V of 1 -> ["init(N) -> {ok, N}.", "handle_call(more, _, N) -> {reply, N + 1, N + 1}.", "code_change(_, S, _) -> {ok, S}."];
        2 -> ["init(N) -> {ok, {N, []}}.", "handle_call(more, _, {N, L}) -> {reply, {two, N + 1}, {N + 1, [N | L]}}.", "code_change(_, N, _) -> {ok, {N, []}}."] end,
    Fs = [begin {ok, T, _} = erl_scan:string(X), {ok, F} = erl_parse:parse_form(T), F end || X <- ["-module(engine).", "-export([init/1, handle_call/3, handle_cast/2, code_change/3]).", "handle_cast(_, S) -> {noreply, S}." | Src]],
    {ok, engine, B} = compile:forms(Fs, []), persistent_term:put({engine, V}, B).

traced(F) ->
    {module, _} = code:ensure_loaded(target), T = spawn(fun() -> calls([]) end), S = trace:session_create(habits2, T, []), trace:function(S, {target, '_', '_'}, true, [local]),
    {P, R} = spawn_monitor(fun() -> receive go -> F() end end), trace:process(S, P, true, [call]), P ! go, receive {'DOWN', R, _, _, _} -> ok end, D = trace:delivered(S, P), receive {trace_delivered, P, D} -> ok end, trace:session_destroy(S), call(T, get).
calls(L) -> receive {trace, _, call, {_, N, _}} -> calls([N | L]); {F, R, get} -> F ! {R, lists:usort(L)} end.
covered(F) -> case cover:is_compiled(target) of false -> {ok, _} = cover:compile_beam(target); _ -> ok end, ok = cover:reset(target), F(), {ok, L} = cover:analyse(target, calls, function), lists:usort([N || {{_, N, _}, C} <- L, C > 0]).

%% The server isn't changed: what it hears is recorded from outside.
recorder(P, Story) ->
    Box = spawn(fun() -> heard_by([]) end), S = trace:session_create(recorder, Box, []), trace:process(S, P, true, ['receive']), fun() -> D = trace:delivered(S, P), receive {trace_delivered, P, D} -> ok end, trace:session_destroy(S), Story(call(Box, get)) end.
heard_by(L) -> receive {trace, _, 'receive', M} -> heard_by([M | L]); {F, R, get} -> F ! {R, lists:reverse(L)} end.
crash_story(Rec, Ms) -> {P, R} = spawn_monitor(fun() -> a_door([]) end), Story = Rec(P), [P ! M || M <- Ms], receive {'DOWN', R, _, _, _} -> Story() end.
a_door(Sofar) -> receive M -> Now = Sofar ++ [M], habits:door(Now), a_door(Now) end.

%% ---------------------------------------------------------------- 08
%% The bad line drops every third message, doubles every fourth, and holds every fifth back behind the next.
line(Kind) -> spawn_link(fun() -> line(Kind, 1, []) end).
line(good, N, _) -> receive {to, P, M} -> P ! M, line(good, N + 1, []) end;
line(bad, N, Held) -> receive {to, P, M} when N rem 3 =:= 0 -> _ = {P, M}, line(bad, N + 1, Held); {to, P, M} when N rem 5 =:= 0 -> line(bad, N + 1, Held ++ [{P, M}]); {to, P, M} -> [P ! M || N rem 4 =:= 0], P ! M, [Q ! X || {Q, X} <- Held], line(bad, N + 1, []) end.
just_send(L, Ms) -> T = self(), R = spawn_link(fun() -> T ! {got, until_silence()} end), [L ! {to, R, M} || M <- Ms], receive {got, X} -> X end.
until_silence() -> receive M -> [M | until_silence()] after 1000 -> [] end.
numbered(L, Ms) -> T = self(), R = spawn_link(fun() -> in_order(L, 1, length(Ms), [], T) end), [send_until(L, R, N, M) || {N, M} <- lists:enumerate(Ms)], receive {got, X} -> X end.
send_until(L, R, N, M) -> L ! {to, R, {N, M, self()}}, acked(L, R, N, M).
acked(L, R, N, M) -> receive {ack, N} -> ok; {ack, _} -> acked(L, R, N, M) after 2 -> send_until(L, R, N, M) end.
in_order(L, Next, Last, Got, T) -> [T ! {got, lists:reverse(Got)} || Next =:= Last + 1, length(Got) =:= Last, get(told) =:= undefined, put(told, yes) =:= undefined],
    receive {Next, M, P} -> L ! {to, P, {ack, Next}}, in_order(L, Next + 1, Last, [M | Got], T); {N, _, P} -> L ! {to, P, {ack, N}}, in_order(L, Next, Last, Got, T) end.
apart(#{new := New, visit := V}) -> {V(x, V(x, V(x, New()))), V(y, V(y, New()))}.

%% A protocol: who does what with a message, and what must be true if the network is cut for good at any moment.
%% Client c asks a to write. If c hears `done`, then b must have the value, because a may never come back.
protocol(OnWrite, OnAck) ->
    #{first => [{a, write}], handle => fun(a, write) -> OnWrite; (a, ack) -> OnAck; (b, copy) -> [{a, ack}]; (c, done) -> [] end, promise => fun(Seen) -> not lists:member({c, done}, Seen) orelse lists:member({b, copy}, Seen) end}.
waits_for_the_copy() -> protocol([{b, copy}], [{c, done}]).
says_done_too_soon() -> protocol([{b, copy}, {c, done}], []).
never_copies() -> protocol([{c, done}], []).
deliver(#{first := Ms, handle := H}, Pick) -> deliver(Ms, [], H, Pick).
deliver([], Seen, _, _) -> Seen;
deliver(Ms, Seen, H, Pick) -> case Pick(Ms) of {deliver, M = {To, What}, Rest} -> deliver(Rest ++ H(To, What), [M | Seen], H, Pick); {drop, _, Rest} -> deliver(Rest, Seen, H, Pick) end.
verdict(#{promise := Ok}, Seen, How) -> case Ok(Seen) of true -> holds; false -> {broken, How} end.
first_broken(_, 1000) -> holds;
first_broken(P, Run) -> put(luck, rand:seed_s(exsss, Run)), case verdict(P, deliver(P, fun by_luck/1), Run) of holds -> first_broken(P, Run + 1); Bad -> Bad end.
by_luck(Ms) -> {I, S} = rand:uniform_s(length(Ms), get(luck)), {D, S1} = rand:uniform_s(4, S), put(luck, S1), M = lists:nth(I, Ms), {case D of 1 -> drop; _ -> deliver end, M, lists:sublist(Ms, I - 1) ++ lists:nthtail(I, Ms)}.
spare() -> server([], fun(get, F, S) -> reply(F, S), S; ({copy, L}, F, _) -> reply(F, ok), L end).
first(Spare, _, How) -> spawn(fun() -> primary(Spare, [], How) end).
primary(Spare, L, How) ->
    receive {F, R, {write, V}} -> New = L ++ [V], case How of copy_first -> call(Spare, {copy, New}); _ -> later end, F ! {R, done}, primary(Spare, New, How);
        {F, R, a_second_passes} -> call(Spare, {copy, L}), F ! {R, ok}, primary(Spare, L, How) end.
