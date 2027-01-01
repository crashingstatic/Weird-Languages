-module(storm).
%% The harder half of the capstone in ../ASPECTS.md: programs that do several things at once, change
%% their mind, never end, and whose copies move to other machines. And a simulated world that breaks
%% them in a way that can be repeated. Run it in this folder, with OTP 29.2.1:
%%   erlc -o /tmp storm.erl && erl +S 1 -noshell -pa /tmp -s storm start 1 5000
%% `+S 1` means one scheduler. With more, the same plan can give different runs.
-compile([export_all, nowarn_export_all]).
-define(DAY, 86400).

%% ================================================================ two programs
%% In the end, either everything is booked exactly once, or nothing is.
trip(Who) ->
    attempt(
        fun() ->
            [Seat, Room] = all([
                fun() -> step({seat, Who}) end,
                fun() -> first([fun() -> step({room, north, Who}) end, fun() -> step({room, south, Who}) end]) end]),
            step({charge, Who}),
            case wait_for(confirm, 3 * ?DAY) of
                confirm -> step({ticket, Who}), {travels, Seat, Room};
                timeout -> give_up(never_confirmed)
            end
        end,
        fun(Why) -> {canceled, Why} end).

%% It pays every month, and never ends. Here it stops after four.
rent(4) -> four_months;
rent(N) -> step({rent, ann}), timeout = wait_for(nothing, 30 * ?DAY), again(N + 1).

%% ================================================================ what programs are made of
step(Do) ->
    P = next(),
    case boss({start, P}) of
        {did, R} -> R;
        go -> boss({did, P, outside({do, key(P), Do})})
    end.

%% All of them, at the same time. If one gives up, so do the others.
all(Fs) ->
    P = next(), Bs = [run(P ++ [I], F) || {I, F} <- lists:enumerate(Fs)],
    collect(Bs, #{}).
collect(Bs, Got) when map_size(Got) =:= length(Bs) -> [maps:get(Ref, Got) || {Ref, _} <- Bs];
collect(Bs, Got) ->
    receive
        {Ref, {ok, V}} when is_reference(Ref) -> collect(Bs, Got#{Ref => V});
        {Ref, {gave_up, Why}} when is_reference(Ref) -> [stop(B) || B <- Bs], give_up(Why)
    end.

%% Whichever is done first. What the others did is undone, also if nobody knows whether they did it.
first(Fs) ->
    P = next(),
    {W, V} = case boss({known, P}) of
        {did, R} -> R;
        new ->
            Bs = [run(P ++ [I], F) || {I, F} <- lists:enumerate(Fs)],
            receive {Ref, {ok, V0}} when is_reference(Ref) -> ok end, [stop(B) || B <- Bs],
            {I0, _} = lists:keyfind(Ref, 2, [{I, R0} || {I, {R0, _}} <- lists:enumerate(Bs)]), boss({did, P, {I0, V0}})
    end,
    [cancel(P ++ [I]) || I <- lists:seq(1, length(Fs)), I =/= W], V.

attempt(F, Else) ->
    P = next(),
    R = case boss({known, P}) of
        {did, R0} -> R0;
        new -> {Ref, _} = run(P ++ [1], F), receive {Ref, R1} -> boss({did, P, R1}) end
    end,
    case R of {ok, V} -> V; {gave_up, Why} -> cancel(P ++ [1]), Else(Why) end.
give_up(Why) -> throw({give_up, Why}).

wait_for(What, Seconds) ->
    P = next(),
    case boss({known, P}) of
        {did, R} -> R;
        new ->
            Until = case boss({known, P ++ [until]}) of {did, T} -> T; new -> boss({did, P ++ [until], outside(now) + Seconds}) end,
            boss({wait, P, What, Until})
    end.

%% Start over with a new argument, and forget the log.
again(Arg) -> boss({again, Arg}), throw({again, Arg}).

%% Undo everything that was begun under this path, the newest first.
cancel(P) ->
    case boss({known, P ++ [canceled]}) of
        {did, _} -> ok;
        new -> [outside({cancel, key(K)}) || K <- boss({close, P})], boss({did, P ++ [canceled], ok})
    end.

run(P, F) ->
    C = get(ctx), Me = self(), Ref = make_ref(),
    {Ref, spawn_link(fun() -> put(ctx, C#{path := P, n := 0}), Me ! {Ref, try {ok, F()} catch throw:{give_up, W} -> {gave_up, W} end} end)}.
stop({Ref, Pid}) -> unlink(Pid), exit(Pid, kill), receive {Ref, _} -> ok after 0 -> ok end.

next() -> C = #{path := P, n := N} = get(ctx), put(ctx, C#{n := N + 1}), P ++ [N + 1].
key(P) -> #{id := Id, gen := G} = get(ctx), case mode() of no_generation -> {Id, P}; _ -> {Id, G, P} end.
boss(Q) -> #{boss := B} = get(ctx), Ref = make_ref(), B ! {ask, Ref, self(), Q}, receive {reply, Ref, A} -> A end.
outside(Q) -> ask(outside, Q).
%% If there's no answer, ask again. Every request can be repeated.
ask(Whom, Q) -> Ref = make_ref(), sim() ! {request, Ref, self(), Whom, Q}, receive {reply, Ref, no_answer} -> ask(Whom, Q); {reply, Ref, A} -> A end.
sim() -> maps:get(sim, get(ctx)).
mode() -> maps:get(mode, get(ctx)).

%% ================================================================ the boss of one program: it owns the log
%% A log is {Generation, Argument, Entries}, the newest entry first. Its copies have a number, because
%% the same machine can be in the old and in the new group.
owner(Ctx, F, Epoch, Group) ->
    put(ctx, Ctx), {Log = {Gen, Arg, _}, Group1} = take_over(Epoch, Group),
    S = #{epoch => Epoch, group => Group1, log => Log, closed => [], waits => [], f => F},
    boss_loop(S#{main => main(F, Gen, Arg)}).
main(F, Gen, Arg) ->
    C = get(ctx), Me = self(),
    spawn_link(fun() -> put(ctx, C#{boss => Me, gen => Gen, path => [], n => 0}),
        try F(Arg) of R -> boss({finished, R}) catch throw:{again, _} -> ok end end).

take_over(E, Group = {No, _}) ->
    Logs = most(Group, {promise, No, E}),
    {_, _, _, Log} = lists:max([{E0, G, length(Es), L} || {E0, L = {G, _, Es}} <- Logs]),
    most(Group, {write, No, E, Log}),
    case Log of {_, _, [{moved, New} | _]} -> take_over(E, New); _ -> {Log, Group} end.

append(S = #{log := {G, A, Es}}, E) -> save(S, {G, A, [E | Es]}).
save(S = #{epoch := E, group := {No, _} = Group}, Log) -> most(Group, {write, No, E, Log}), S#{log := Log}.

%% Two of three, or die because somebody else took over.
most({_, Ms}, Q) -> Refs = #{send(M, Q) => M || M <- Ms}, most(Refs, Q, []).
most(_, _, [A, B]) -> [A, B];
most(Refs, Q, As) ->
    receive
        {reply, Ref, no_answer} when is_map_key(Ref, Refs) -> {M, Refs1} = maps:take(Ref, Refs), most(Refs1#{send(M, Q) => M}, Q, As);
        {reply, Ref, no} when is_map_key(Ref, Refs) -> exit(somebody_else_took_over);
        {reply, Ref, {ok, A}} when is_map_key(Ref, Refs) -> most(maps:remove(Ref, Refs), Q, [A | As])
    end.
send(M, Q) -> Ref = make_ref(), sim() ! {request, Ref, self(), {disk, M}, Q}, Ref.

boss_loop(S = #{log := {G, _, Es}, closed := Closed, waits := Ws}) ->
    receive
        {ask, Ref, P, {known, K}} -> P ! {reply, Ref, did(K, Es)}, boss_loop(S);
        {ask, Ref, P, {start, K}} ->
            case {did(K, Es), lists:any(fun(C) -> lists:prefix(C, K) end, Closed), lists:member({began, K}, Es)} of
                {{did, R}, _, _} -> P ! {reply, Ref, {did, R}}, boss_loop(S);
                {new, true, _} -> boss_loop(S);
                {new, _, true} -> P ! {reply, Ref, go}, boss_loop(S);
                _ -> S1 = case mode() of not_begun -> S; _ -> append(S, {began, K}) end, P ! {reply, Ref, go}, boss_loop(S1)
            end;
        {ask, Ref, P, {did, K, R}} ->
            case did(K, Es) of
                {did, R0} -> P ! {reply, Ref, R0}, boss_loop(S);
                new -> S1 = append(S, {did, K, R}), P ! {reply, Ref, R}, boss_loop(S1)
            end;
        {ask, Ref, P, {close, K}} -> P ! {reply, Ref, [B || {began, B} <- Es, lists:prefix(K, B)]}, boss_loop(S#{closed := [K | Closed]});
        {ask, Ref, P, {wait, K, What, Until}} -> Alarm = send_alarm(Until), boss_loop(look(S#{waits := [{Ref, P, K, What, Alarm} | Ws]}));
        {ask, Ref, P, {again, Arg}} ->
            Kept = lists:usort([X || X = {got, _, _} <- Es] ++ [{used, Id} || {did, _, {message, Id, _}} <- Es] ++ [X || X = {used, _} <- Es]),
            S1 = save(S, {G + 1, Arg, Kept}), P ! {reply, Ref, ok}, boss_loop(S1#{main := main(maps:get(f, S), G + 1, Arg), closed := []});
        {ask, Ref, P, {finished, R}} -> S1 = append(S, {did, [finished], R}), P ! {reply, Ref, ok}, sim() ! {finished, R}, boss_loop(S1);
        {reply, Alarm, rings} ->
            case lists:keytake(Alarm, 5, Ws) of
                {value, {Ref, P, K, _, _}, Ws1} -> S1 = append(S, {did, K, timeout}), P ! {reply, Ref, timeout}, boss_loop(S1#{waits := Ws1});
                false -> boss_loop(S)
            end;
        {reply, _, _} -> boss_loop(S);
        {message, Ref, Id, What} ->
            case [x || {got, I, _} <- Es, I =:= Id] of
                [_ | _] -> sim() ! {got_it, Ref}, boss_loop(S);
                [] -> mode() =:= early_answer andalso (sim() ! {got_it, Ref}), S1 = append(S, {got, Id, What}), sim() ! {got_it, Ref}, boss_loop(look(S1))
            end;
        {move, New} -> boss_loop(move(S, New))
    end.
did(K, Es) -> case [R || {did, K0, R} <- Es, K0 =:= K] of [{message, _, What} | _] -> {did, What}; [R | _] -> {did, R}; [] -> new end.
send_alarm(Until) -> Ref = make_ref(), sim() ! {request, Ref, self(), outside, {alarm, Until}}, Ref.

%% Is there a message that somebody waits for?
look(S = #{waits := Ws, log := {_, _, Es}}) ->
    Used = [Id || {did, _, {message, Id, _}} <- Es] ++ [Id || {used, Id} <- Es],
    case [{W, Id, What} || W = {_, _, _, What, _} <- Ws, {got, Id, What0} <- Es, What0 =:= What, not lists:member(Id, Used)] of
        [{W = {Ref, P, K, _, _}, Id, What} | _] -> S1 = append(S, {did, K, {message, Id, What}}), P ! {reply, Ref, What}, look(S1#{waits := Ws -- [W]});
        [] -> S
    end.

%% First the new group has everything. Then the old one says where it went. Then the old one is done.
move(S = #{epoch := E, group := Old = {No, _}, log := Log = {G, A, Es}}, Ms) ->
    New = {No + 1, Ms}, Tell = fun() -> most(Old, {write, No, E, {G, A, [{moved, New} | Es]}}) end,
    mode() =:= moved_too_early andalso Tell(),
    most(New, {promise, No + 1, E}), most(New, {write, No + 1, E, Log}), Tell(), sim() ! {moved, New},
    S#{group := New}.

%% ================================================================ the simulated world
%% Disks, services, the network and the clock are data in one process. The programs are real. Nothing
%% moves until every process of the program waits, and then exactly one thing happens. So a run only
%% depends on its plan: a list of {Step, Fault}.
simulate(F, Arg, Mode, Plan) ->
    {P, R} = spawn_monitor(fun() -> exit({result, sim(F, Arg, Mode, Plan)}) end),
    receive {'DOWN', R, _, _, {result, X}} -> X; {'DOWN', R, _, _, W} -> {crash, W} after 20000 -> exit(P, kill), too_slow end.

sim(F, Arg, Mode, Plan) ->
    put(family, []),
    S = #{f => F, arg => Arg, mode => Mode, plan => Plan, step => 0, seq => 0, queue => [], disks => #{M => #{} || M <- [1, 2, 3, 4, 5]}, off => none,
        owners => [], epoch => 0, group => {0, [1, 2, 3]}, now => 0, alarms => [], done => #{}, canceled => #{}, order => [],
        message => unsent, acked => never, finished => [], trace => []},
    sim_loop(start_owner(S, 1)).

start_owner(S = #{f := F, mode := Mode, epoch := E, group := G, owners := Os}, M) ->
    C = #{sim => self(), id => t, mode => Mode}, P = spawn(fun() -> receive start -> owner(C, F, {E + 1, M}, G) end end),
    1 = erlang:trace(P, true, [procs, set_on_spawn]), put(family, [P | get(family)]), P ! start,
    note(S#{epoch := E + 1, owners := [{M, P} | Os]}, {owner, M}).
note(S = #{trace := T, step := N}, X) -> S#{trace := [{N, X} | T]}.

sim_loop(S0) ->
    quiet(), S = #{step := N, plan := Plan} = take(S0),
    {Now, Later} = lists:partition(fun({K, _}) -> K =< N end, Plan),
    case lists:foldl(fun({_, Fault}, A) -> fault(Fault, A) end, S#{plan := Later}, Now) of
        #{step := N1} = S1 when N1 > 4000 -> {stuck, S1};
        S1 when Now =/= [] -> sim_loop(S1#{step := N + 1});
        S1 -> next_event(S1#{step := N + 1})
    end.

take(S = #{seq := Q, queue := Qu, step := N}) ->
    receive
        {request, Ref, P, outside, {alarm, T}} -> take(S#{alarms := [{T, Ref, P} | maps:get(alarms, S)]});
        {request, Ref, P, Whom, What} -> take(S#{seq := Q + 1, queue := Qu ++ [{N, Q, {request, Ref, P, Whom, What}}]});
        {got_it, _} -> take(case S of #{acked := never, now := T} -> S#{acked := T, message := acked}; _ -> S end);
        {moved, {No, _} = G} -> take(case S of #{group := {No0, _}} when No > No0 -> forget_old(S#{group := G}); _ -> S end);
        {finished, R} -> take(S#{finished := lists:usort([R | maps:get(finished, S)])})
    after 0 -> S end.

%% Once a group has moved, its logs are deleted. What's left is a note that says so. (Without it, an
%% empty answer looks like a program that has never run.)
forget_old(S = #{group := {New, _}, disks := Ds, mode := Mode}) ->
    S#{disks := maps:map(fun(_, D) -> case Mode of no_note -> maps:filter(fun(No, _) -> No >= New end, D); _ -> maps:map(fun(No, _) when No < New -> gone; (_, X) -> X end, D) end end, Ds)}.

next_event(S = #{queue := Qu, off := Off, alarms := As, finished := Fin, owners := Os}) ->
    Ready = [X || X = {_, _, {_, _, _, Whom, _}} <- Qu, Whom =/= {disk, Off}] ++ [X || X = {_, _, {answer, _, _, _}} <- Qu],
    Alive = [O || O = {_, P} <- Os, is_process_alive(P)],
    case {lists:sort(Ready), Alive, Fin} of
        {[X | _], _, _} -> sim_loop(deliver(X, S#{queue := Qu -- [X]}));
        {[], _, [_ | _]} when Off =:= none -> {done, S};
        {[], _, _} when Off =/= none -> sim_loop(S#{off := none});
        {[], [], _} -> sim_loop(start_owner(S, 2));
        {[], _, _} -> case {S, lists:sort([A || A = {_, _, P} <- As, is_process_alive(P)])} of
            {#{message := sent}, _} -> sim_loop(send_message(S));
            {_, [{T, Ref, P} | _]} -> P ! {reply, Ref, rings}, sim_loop(note(S#{now := max(T, maps:get(now, S)), alarms := As -- [{T, Ref, P}]}, {clock, T}));
            _ -> {stuck, S}
        end
    end.

deliver({_, _, {answer, Ref, P, A}}, S) -> P ! {reply, Ref, A}, S;
deliver({_, _, {request, Ref, P, Whom, Q}}, S = #{seq := Sq, queue := Qu, step := N}) ->
    {A, S1} = handle(Whom, Q, S), (S1#{seq := Sq + 1, queue := Qu ++ [{N, Sq, {answer, Ref, P, A}}]}).

handle({disk, M}, Q, S = #{disks := Ds, mode := Mode}) -> #{M := D} = Ds, {A, D1} = disk(Mode, Q, D), {A, S#{disks := Ds#{M := D1}}};
handle(outside, now, S = #{now := T}) -> {T, S};
handle(outside, {do, K, Do}, S = #{done := Done, canceled := C, order := O}) ->
    case {Done, C} of
        {#{K := A}, _} -> {A, S};
        {_, #{K := _}} -> {canceled, S};
        _ -> A = {element(1, Do), length(O)}, {A, note(S#{done := Done#{K => A}, order := [{K, Do, A} | O]}, {does, K, Do})}
    end;
handle(outside, {cancel, K}, S = #{done := Done, canceled := C, mode := Mode}) ->
    case is_map_key(K, Done) orelse Mode =/= cancel_forgets of true -> {ok, note(S#{canceled := C#{K => yes}}, {cancels, K})}; false -> {ok, S} end.

disk(_, {_, No, _}, D) when map_get(No, D) =:= gone -> {no, D};
disk(_, {_, No, _, _}, D) when map_get(No, D) =:= gone -> {no, D};
disk(Mode, {promise, No, E}, D) ->
    {P, AE, L} = maps:get(No, D, {{0, 0}, {0, 0}, {0, first, []}}),
    case E > P orelse Mode =:= no_epochs of true -> {{ok, {AE, L}}, D#{No => {E, AE, L}}}; false when E =:= P -> {{ok, {AE, L}}, D}; false -> {no, D} end;
disk(Mode, {write, No, E, L}, D) ->
    {P, AE, L0} = maps:get(No, D, {{0, 0}, {0, 0}, {0, first, []}}),
    %% The same owner's older write can arrive after its newer one.
    case E >= P orelse Mode =:= no_epochs of
        true when AE =:= E, Mode =/= no_epochs -> {{ok, ok}, D#{No => {E, E, case size_of(L) >= size_of(L0) of true -> L; false -> L0 end}}};
        true -> {{ok, ok}, D#{No => {E, E, L}}};
        false -> {no, D}
    end.
size_of({G, _, Es}) -> {G, length(Es)}.

%% ================================================================ what can go wrong
fault({delay, D}, S = #{queue := Qu, step := N}) -> case lists:sort(Qu) of [] -> S; [X = {_, Q, M} | _] -> note(S#{queue := [{N + D, Q, M} | Qu -- [X]]}, {delay, D, short(M)}) end;
fault(lose, S = #{queue := Qu, step := N}) ->
    case lists:sort(Qu) of
        [X = {_, Q, {request, Ref, P, _, _} = M} | _] -> note(S#{queue := [{N + 20, Q, {answer, Ref, P, no_answer}} | Qu -- [X]]}, {lost, short(M)});
        [X = {_, Q, {answer, Ref, P, _} = M} | _] -> note(S#{queue := [{N + 20, Q, {answer, Ref, P, no_answer}} | Qu -- [X]]}, {lost, short(M)});
        _ -> S
    end;
fault({twice, D}, S = #{queue := Qu, step := N, seq := Sq}) -> case lists:sort(Qu) of [{_, _, M} | _] -> note(S#{seq := Sq + 1, queue := Qu ++ [{N + D, Sq, M}]}, {twice, short(M)}); _ -> S end;
fault({dies, M}, S = #{owners := Os}) ->
    [exit(P, kill) || {M0, P} <- Os, M0 =:= M], S1 = note(S#{off := M, owners := [O || O = {M0, _} <- Os, M0 =/= M]}, {dies, M}),
    case [x || {_, P} <- maps:get(owners, S1), is_process_alive(P)] of [] -> start_owner(S1, M rem 5 + 1); _ -> S1 end;
fault(back, S) -> note(S#{off := none}, back);
fault({takes_over, M}, S = #{off := Off}) when M =/= Off -> start_owner(S, M);
fault(four_days, S = #{now := T, alarms := As}) ->
    T1 = T + 4 * ?DAY, {Ring, Rest} = lists:partition(fun({A, _, _}) -> A =< T1 end, As), [P ! {reply, Ref, rings} || {_, Ref, P} <- Ring], note(S#{now := T1, alarms := Rest}, four_days);
fault(confirm, S = #{message := unsent}) -> send_message(note(S#{message := sent}, confirm));
fault({move, Ms}, S = #{owners := [{_, P} | _]}) -> P ! {move, Ms}, note(S, {move, Ms});
fault(_, S) -> S.
send_message(S = #{owners := Os}) -> case [P || {_, P} <- Os, is_process_alive(P)] of [P | _] -> P ! {message, x, m1, confirm}, S; [] -> S end.
short({request, _, _, Whom, Q}) -> {to, Whom, case Q of {write, No, E, {G, _, [Last | _]}} -> {write, No, E, G, Last}; _ -> Q end};
short({answer, _, _, A}) -> {answer, case A of {ok, {_, {_, _, _}}} -> log; _ -> A end}.

%% Every process of the program waits. Two looks in a row must see the same, and nobody at work.
%% Tracing tells us about every process that the program starts.
family() -> receive {trace, _, spawn, P, _} -> put(family, [P | get(family)]), family(); T when element(1, T) =:= trace -> family() after 0 -> get(family) end.
quiet() -> quiet(look_around()).
quiet(Before) -> case look_around() of Before when Before =/= busy -> ok; Other -> erlang:yield(), quiet(Other) end.
look_around() ->
    Ps = [P || P <- family(), is_process_alive(P)], put(family, Ps),
    Is = [process_info(P, [status, reductions]) || P <- Ps],
    case lists:any(fun([{status, St} | _]) -> St =/= waiting; (_) -> true end, Is) of true -> busy; false -> lists:zip(Ps, Is) end.

%% ================================================================ did it keep its promise?
judge(trip, {done, S = #{finished := Fin, acked := Ack}}) ->
    Left = lists:sort([Do || {_, Do, _} <- active(S)]),
    case Fin of
        [{travels, _, Room}] ->
            Rooms = [Do || {_, Do, A} <- active(S), A =:= Room],
            case {Left, Rooms} of {[{charge, ann}, {seat, ann}, {ticket, ann}, {room, _, ann}], [{room, _, ann}]} -> ok; _ -> {wrong, travels, Left} end;
        [{canceled, _}] when Ack < 3 * ?DAY -> {wrong, forgot_the_confirmation};
        [{canceled, _}] -> case Left of [] -> ok; _ -> {wrong, canceled, Left} end;
        _ -> {wrong, Fin}
    end;
judge(rent, {done, S = #{finished := Fin}}) -> N = length(active(S)), case {Fin, N} of {[four_months], 3} -> ok; _ -> {wrong, Fin, {paid, N}} end;
judge(_, {stuck, _}) -> stuck;
judge(_, X) -> X.
active(#{order := O, canceled := C}) -> [X || X = {K, _, _} <- O, not is_map_key(K, C)].

test(Prog, Mode, Plan) -> judge(Prog, simulate(prog(Prog), x, Mode, Plan)).
prog(trip) -> fun(first) -> trip(ann) end;
prog(rent) -> fun(first) -> rent(1); (N) -> rent(N) end.

%% Plan number Seed. It doesn't depend on the plans before it.
plan(Seed) ->
    S0 = rand:seed_s(exsss, Seed), {N, S1} = rand:uniform_s(14, S0),
    {Fs, _} = lists:mapfoldl(fun(_, S) -> {K, Sa} = rand:uniform_s(260, S), {F, Sb} = one(Sa), {{K, F}, Sb} end, S1, lists:seq(1, N + 2)), lists:sort(Fs).
one(S) ->
    {K, S1} = rand:uniform_s(16, S), {M, S2} = rand:uniform_s(5, S1), {D, S3} = rand:uniform_s(120, S2),
    {case K of
        _ when K =< 4 -> {delay, D}; 5 -> lose; 6 -> lose; 7 -> {twice, D}; 8 -> {dies, M}; 9 -> {dies, M}; 10 -> back; 11 -> {takes_over, M}; 12 -> {takes_over, M};
        13 -> four_days; 14 -> confirm; 15 -> confirm; 16 -> {move, lists:sublist(lists:nthtail(M - 1, [1, 2, 3, 4, 5, 1, 2]), 3)}
     end, S3}.

%% Drop faults as long as it's still wrong.
shrink(Prog, Mode, Plan) -> case [P || F <- Plan, P <- [Plan -- [F]], test(Prog, Mode, P) =/= ok] of [] -> Plan; [P | _] -> shrink(Prog, Mode, P) end.

find(Prog, Mode, Seeds) -> case [Seed || Seed <- Seeds, test(Prog, Mode, plan(Seed)) =/= ok] of [] -> none; [Seed | _] -> Seed end.
%% The same, but it stops at the first.
first_bad(_, _, N, Max) when N > Max -> none;
first_bad(Prog, Mode, N, Max) -> case test(Prog, Mode, plan(N)) of ok -> first_bad(Prog, Mode, N + 1, Max); _ -> N end.

%% Mistakes that a student could make, and the program that shows each.
mistakes() -> [
    {trip, no_epochs, "everyone may write"},
    {trip, not_begun, "a step is written down only when it's done"},
    {trip, cancel_forgets, "the service ignores a cancel for something it hasn't seen"},
    {trip, early_answer, "say 'got it' before it's written down"},
    {trip, moved_too_early, "say where the copies went before they're there"},
    {trip, no_note, "a retired machine answers with an empty log"},
    {rent, no_generation, "number the steps from 1 again after starting over"}].

start(Args) ->
    [From, N] = [list_to_integer(atom_to_list(A)) || A <- Args], logger:set_primary_config(level, none),
    [io:format("right engine, ~s, plans ~b to ~b: ~p~n", [P, From, From + N - 1, find(P, right, lists:seq(From, From + N - 1))]) || P <- [trip, rent]],
    Trace = fun(Seed) -> {_, #{trace := T}} = simulate(prog(trip), x, right, plan(Seed)), T end,
    From =:= 1 andalso begin
        io:format("run 300 plans 5 times each: ~b of them differ~n", [length([S || S <- lists:seq(1, 300), length(lists:usort([Trace(S) || _ <- lists:seq(1, 5)])) > 1])]),
        [begin Bad = first_bad(P, Mode, 1, 5000), Small = shrink(P, Mode, plan(Bad)), io:format("~s~n    plan ~b, smallest: ~0p~n    ~0p~n", [What, Bad, Small, test(P, Mode, Small)]) end || {P, Mode, What} <- mistakes()]
    end, halt().
