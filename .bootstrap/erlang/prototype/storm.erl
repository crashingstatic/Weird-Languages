-module(storm).
%% The harder half of the capstone in ../CAPSTONE.md: programs that do several things at once, change
%% their mind, never end, and whose copies move to other machines. And a simulated world that breaks
%% them in a way that can be repeated. Run it in this folder, with OTP 29.2.1:
%%   erlc -o /tmp storm.erl && erl -noshell -pa /tmp -s storm start 1 3000
%% Only one scheduler is online while it runs. With more, the same plan can give different runs.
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
ask(Whom, Q) -> Ref = make_ref(), sim() ! {request, Ref, {here(), self()}, Whom, Q}, receive {reply, Ref, no_answer} -> ask(Whom, Q); {reply, Ref, A} -> A end.
sim() -> maps:get(sim, get(ctx)).
mode() -> maps:get(mode, get(ctx)).
here() -> maps:get(here, get(ctx)).

%% ================================================================ the boss of one program: it owns the log
%% A log is {Generation, Argument, Entries}, the newest entry first. Its copies have a number, because
%% the same machine can be in the old and in the new group.
owner(Ctx, F, Me, Hint) ->
    put(ctx, Ctx), {Log = {Gen, Arg, _}, Group, Epoch} = take_over(Me, Hint),
    S = #{epoch => Epoch, group => Group, log => Log, closed => [], waits => [], f => F},
    boss_loop(S#{main => main(F, Gen, Arg)}).
main(F, Gen, Arg) ->
    C = get(ctx), Me = self(),
    spawn_link(fun() -> put(ctx, C#{boss => Me, gen => Gen, path => [], n => 0}),
        try F(Arg) of R -> boss({finished, R}) catch throw:{again, _} -> ok end end).

%% One more than the highest number that two of them know. Two owners can choose the same number, so it's
%% not the whole epoch.
take_over(Me, Group = {No, _}) ->
    E = {lists:max([N || {N, _} <- most(Group, {highest, No})]) + 1, case mode() of same_epoch -> here(); _ -> Me end},
    Logs = most(Group, {promise, No, E}),
    Best = case mode() of
        longest_log -> {Best0, _, L0} = lists:max([{size_of(L), {-N0, W}, L} || {{N0, W}, L} <- Logs]), {Best0, L0};
        _ -> lists:max([{{E0, size_of(L)}, L} || {E0, L} <- Logs])
    end,
    case Best of
        {_, Note = {moved, New}} ->
            %% Perhaps only one of them has the note. Before anybody follows it, two of them must.
            mode() =:= weak_note orelse most(Group, {write, No, E, Note}), sim() ! {knows, here(), New}, take_over(Me, New);
        {_, Log} -> sim() ! {log, taken, {No, E}, Log}, most(Group, {write, No, E, Log}), {Log, Group, E}
    end.

append(S = #{log := {G, A, Es}}, E) -> save(S, {G, A, [E | Es]}).
save(S = #{epoch := E, group := {No, _} = Group}, Log) -> most(Group, {write, No, E, Log}), sim() ! {log, confirmed, {No, E}, Log}, S#{log := Log}.

%% Two of three, or die because somebody else took over.
most({_, Ms}, Q) -> Refs = #{send(M, Q) => M || M <- Ms}, most(Refs, Q, []).
most(_, _, [A, B]) -> [A, B];
most(Refs, Q, As) ->
    receive
        {reply, Ref, no_answer} when is_map_key(Ref, Refs) -> {M, Refs1} = maps:take(Ref, Refs), most(Refs1#{send(M, Q) => M}, Q, As);
        {reply, Ref, no} when is_map_key(Ref, Refs) -> exit(somebody_else_took_over);
        {reply, Ref, {ok, A}} when is_map_key(Ref, Refs) -> most(maps:remove(Ref, Refs), Q, [A | As])
    end.
send(M, Q) -> Ref = make_ref(), sim() ! {request, Ref, {here(), self()}, {disk, M}, Q}, Ref.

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
send_alarm(Until) -> Ref = make_ref(), sim() ! {request, Ref, {here(), self()}, outside, {alarm, Until}}, Ref.

%% Is there a message that somebody waits for?
look(S = #{waits := Ws, log := {_, _, Es}}) ->
    Used = [Id || {did, _, {message, Id, _}} <- Es] ++ [Id || {used, Id} <- Es],
    case [{W, Id, What} || W = {_, _, _, What, _} <- Ws, {got, Id, What0} <- Es, What0 =:= What, not lists:member(Id, Used)] of
        [{W = {Ref, P, K, _, _}, Id, What} | _] -> S1 = append(S, {did, K, {message, Id, What}}), P ! {reply, Ref, What}, look(S1#{waits := Ws -- [W]});
        [] -> S
    end.

%% It keeps its epoch. Whoever has been replaced must not get a new one by moving.
%% First the new group has everything. Then the old one says where it went. Then the old one is done.
move(S = #{epoch := {_, Me} = E, group := Old = {No, _}, log := Log}, Ms) ->
    New = {No + 1, Ms}, Tell = fun() -> most(Old, {write, No, E, {moved, New}}) end,
    mode() =:= moved_too_early andalso Tell(),
    E1 = case mode() of new_epoch -> {lists:max([N || {N, _} <- most(New, {highest, No + 1})]) + 1, Me}; _ -> E end,
    most(New, {promise, No + 1, E1}), most(New, {write, No + 1, E1, Log}), Tell(), sim() ! {moved, here(), New},
    S#{group := New, epoch := E1}.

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
        cut => none, logs => [], owners => [], epoch => 0, hints => #{M => {0, [1, 2, 3]} || M <- [1, 2, 3, 4, 5]}, now => 0, alarms => [], done => #{}, canceled => #{}, order => [],
        message => unsent, acked => never, finished => [], trace => []},
    sim_loop(start_owner(S, 1)).

start_owner(S = #{f := F, mode := Mode, epoch := E, hints := Hs, owners := Os}, M) ->
    C = #{sim => self(), id => t, mode => Mode, here => M}, P = spawn(fun() -> receive start -> owner(C, F, E + 1, map_get(M, Hs)) end end),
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
        {request, Ref, {_, P}, outside, {alarm, T}} -> take(S#{alarms := [{T, Ref, P} | maps:get(alarms, S)]});
        {request, Ref, P, Whom, What} -> take(S#{seq := Q + 1, queue := Qu ++ [{N, Q, {request, Ref, P, Whom, What}}]});
        {got_it, _} -> take(case S of #{acked := never, now := T} -> S#{acked := T, message := acked}; _ -> S end);
        {log, What, When, Log} -> take(S#{logs := [{What, When, Log} | maps:get(logs, S)]});
        {moved, _, G} -> take(everyone_knows(S, G));
        {knows, M, G} -> take(S#{hints := (maps:get(hints, S))#{M := G}});
        {finished, R} -> take(S#{finished := lists:usort([R | maps:get(finished, S)])})
    after 0 -> S end.

%% Whoever can be reached is told where the copies are now. The others find out from the notes.
everyone_knows(S = #{hints := Hs, off := Off, cut := Cut}, G = {No, _}) ->
    S1 = S#{hints := maps:map(fun(M, {No0, _}) when M =/= Off, M =/= Cut, No0 < No -> G; (_, G0) -> G0 end, Hs)},
    case S of #{mode := no_note, disks := Ds} -> S1#{disks := maps:map(fun(_, D) -> maps:filter(fun(N, _) -> N >= No end, D) end, Ds)}; _ -> S1 end.

next_event(S = #{queue := Qu, off := Off, cut := Cut, alarms := As, finished := Fin, owners := Os}) ->
    Ready = [X || X = {_, _, M} <- Qu, arrives(M, Off, Cut)],
    Alive = [O || O = {_, P} <- Os, is_process_alive(P)],
    Whole = Off =:= none andalso Cut =:= none,
    case {lists:sort(Ready), Alive, Fin} of
        {[X | _], _, _} -> sim_loop(deliver(X, S#{queue := Qu -- [X]}));
        {[], _, [_ | _]} when Whole -> {done, S};
        {[], _, _} when not Whole -> sim_loop(S#{off := none, cut := none});
        {[], [], _} -> sim_loop(start_owner(S, 2));
        {[], _, _} -> case {S, lists:sort([A || A = {_, _, P} <- As, is_process_alive(P)])} of
            {#{message := sent}, _} -> sim_loop(send_message(S));
            {_, [{T, Ref, P} | _]} -> P ! {reply, Ref, rings}, sim_loop(note(S#{now := max(T, maps:get(now, S)), alarms := As -- [{T, Ref, P}]}, {clock, T}));
            _ -> {stuck, S}
        end
    end.

%% A machine that's off gets nothing. One that's cut off only reaches its own disk, and the services.
arrives({request, _, {From, _}, {disk, M}, _}, Off, Cut) -> M =/= Off andalso (From =:= M orelse (M =/= Cut andalso From =/= Cut));
arrives(_, _, _) -> true.

deliver({_, _, {answer, Ref, P, A}}, S) -> P ! {reply, Ref, A}, S;
deliver({_, _, {request, Ref, {_, P}, Whom, Q}}, S = #{seq := Sq, queue := Qu, step := N}) ->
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

disk(_, {highest, No}, D) -> case D of #{No := {P, _, _}} -> {{ok, P}, D}; _ -> {{ok, {0, 0}}, D} end;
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
%% A note is the last thing that's written, so it's larger than every log.
size_of({moved, _}) -> {moved, 0};
size_of({G, _, Es}) -> {G, length(Es)}.

%% ================================================================ what can go wrong
fault({delay, D}, S = #{queue := Qu, step := N}) -> case lists:sort(Qu) of [] -> S; [X = {_, Q, M} | _] -> note(S#{queue := [{N + D, Q, M} | Qu -- [X]]}, {delay, D, short(M)}) end;
fault(lose, S = #{queue := Qu, step := N}) ->
    case lists:sort(Qu) of
        [X = {_, Q, {request, Ref, {_, P}, _, _} = M} | _] -> note(S#{queue := [{N + 20, Q, {answer, Ref, P, no_answer}} | Qu -- [X]]}, {lost, short(M)});
        [X = {_, Q, {answer, Ref, P, _} = M} | _] -> note(S#{queue := [{N + 20, Q, {answer, Ref, P, no_answer}} | Qu -- [X]]}, {lost, short(M)});
        _ -> S
    end;
fault({twice, D}, S = #{queue := Qu, step := N, seq := Sq}) -> case lists:sort(Qu) of [{_, _, M} | _] -> note(S#{seq := Sq + 1, queue := Qu ++ [{N + D, Sq, M}]}, {twice, short(M)}); _ -> S end;
%% What a machine was about to send may be gone as well, or it may be on its way.
fault({dies, M, Mail}, S = #{owners := Os, queue := Qu}) ->
    [exit(P, kill) || {M0, P} <- Os, M0 =:= M],
    S1 = note(S#{off := M, owners := [O || O = {M0, _} <- Os, M0 =/= M], queue := [X || X = {_, _, X0} <- Qu, not (Mail =:= lost andalso sender(X0) =:= M)]}, {dies, M, Mail}),
    case [x || {_, P} <- maps:get(owners, S1), is_process_alive(P)] of [] -> start_owner(S1, M rem 5 + 1); _ -> S1 end;
%% The others think that it's dead. It thinks that the others are dead.
fault({cut, M}, S = #{owners := Os, off := Off}) ->
    S1 = note(S#{cut := M}, {cut, M}), Next = M rem 5 + 1,
    case [x || {M0, P} <- Os, M0 =/= M, is_process_alive(P)] of [] when Next =/= Off -> start_owner(S1, Next); _ -> S1 end;
fault(back, S) -> note(S#{off := none, cut := none}, back);
fault({takes_over, M}, S = #{off := Off}) when M =/= Off -> start_owner(S, M);
fault(four_days, S = #{now := T, alarms := As}) ->
    T1 = T + 4 * ?DAY, {Ring, Rest} = lists:partition(fun({A, _, _}) -> A =< T1 end, As), [P ! {reply, Ref, rings} || {_, Ref, P} <- Ring], note(S#{now := T1, alarms := Rest}, four_days);
fault(confirm, S = #{message := unsent}) -> send_message(note(S#{message := sent}, confirm));
fault({move, Ms}, S = #{owners := [{_, P} | _]}) -> P ! {move, Ms}, note(S, {move, Ms});
fault(_, S) -> S.
sender({request, _, {M, _}, _, _}) -> M;
sender(_) -> none.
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
%% What was confirmed is in every later owner's log.
judge(notes, X) -> judge(log, X);
judge(log, {done, #{logs := Logs}}) ->
    Lost = [{W1, W2} || {confirmed, W1, L1} <- Logs, {taken, W2, L2} <- Logs, W1 < W2, not has_all(L1, L2)],
    case Lost of [] -> ok; _ -> {lost, hd(lists:sort(Lost))} end;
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

has_all({G1, _, _}, {G2, _, _}) when G1 < G2 -> true;
has_all({G, _, Es1}, {G, _, Es2}) -> lists:suffix(Es1, Es2);
has_all(_, _) -> false.

test(Prog, Mode, Plan) -> judge(Prog, simulate(prog(Prog), x, Mode, Plan)).
prog(log) -> prog(trip);
%% Not a program that anybody would write: each owner has something else to say.
prog(notes) -> fun(first) -> [boss({did, [I], {here(), I}}) || I <- lists:seq(1, 12)], noted end;
prog(trip) -> fun(first) -> trip(ann) end;
prog(rent) -> fun(first) -> rent(1); (N) -> rent(N) end.

%% Plan number Seed. It doesn't depend on the plans before it. Two things make it much better than faults that
%% are simply chosen at random:
%% - Each plan uses only a few kinds of faults, and more of each.
%% - In two of three plans, the network is bad all the time. Most mistakes need a write that only some disks get.
%% With both, the rarest mistake below is found in one of 2,000 plans. Before, it was one of 60,000.
plan(Prog, Seed) ->
    %% For the log alone, only what happens to machines and to the network between them.
    Few = plan1(Seed, case Prog of notes -> [4, 5, 6, 8, 9, 8, 9]; _ -> lists:seq(1, 9) end),
    {Noise, S1} = rand:uniform_s(3, rand:seed_s(exsss, -Seed)),
    {Bad, _} = lists:mapfoldl(fun(K, S) -> {X, Sa} = rand:uniform_s(10, S), {D, Sb} = rand:uniform_s(60, Sa), {[{K, {delay, D}} || X < 2 * Noise - 1], Sb} end, S1, lists:seq(1, 200)),
    lists:sort(lists:append([Few | Bad])).
plan1(Seed, AllKinds) ->
    S0 = rand:seed_s(exsss, Seed), {HowMany, S1} = rand:uniform_s(4, S0), {N, S2} = rand:uniform_s(14, S1), {Span, S3} = rand:uniform_s(4, S2),
    {Kinds, S4} = lists:mapfoldl(fun(_, S) -> {I, Sx} = rand:uniform_s(length(AllKinds), S), {lists:nth(I, AllKinds), Sx} end, S3, lists:seq(1, HowMany)),
    {Fs, _} = lists:mapfoldl(fun(_, S) ->
        {K, Sa} = rand:uniform_s(Span * 65, S), {Kind, Sb} = rand:uniform_s(HowMany, Sa), {F, Sc} = one(lists:nth(Kind, Kinds), Sb), {{K, F}, Sc} end, S4, lists:seq(1, N + 2)),
    {At, _} = rand:uniform_s(260, rand:seed_s(exsss, -Seed)),
    lists:sort([{At, confirm} || Seed rem 4 > 0] ++ Fs).
one(Kind, S) ->
    {M, S1} = rand:uniform_s(5, S), {D, S2} = rand:uniform_s(120, S1),
    {case Kind of
        1 -> {delay, D}; 2 -> lose; 3 -> {twice, D}; 4 -> {dies, M, lists:nth(1 + D rem 2, [sent, lost])}; 5 -> back; 6 -> {takes_over, M};
        7 -> four_days; 8 -> {move, lists:sublist(lists:nthtail(M - 1, [1, 2, 3, 4, 5, 1, 2]), 3)}; 9 -> {cut, M}
     end, S2}.

%% Drop faults as long as it's still wrong.
shrink(Prog, Mode, Plan) -> case [P || F <- Plan, P <- [Plan -- [F]], test(Prog, Mode, P) =/= ok] of [] -> Plan; [P | _] -> shrink(Prog, Mode, P) end.

%% All of them are tried.
find(Prog, Mode, Seeds) -> case [Seed || Seed <- Seeds, test(Prog, Mode, plan(Prog, Seed)) =/= ok] of [] -> none; [Seed | _] -> Seed end.
%% The same, but it stops at the first.
first_bad(_, _, N, Max) when N > Max -> none;
first_bad(Prog, Mode, N, Max) -> case test(Prog, Mode, plan(Prog, N)) of ok -> first_bad(Prog, Mode, N + 1, Max); _ -> N end.

%% Mistakes that a student could make, and the program that shows each.
mistakes() -> [
    {notes, no_epochs, "everyone may write"},
    {notes, same_epoch, "two owners on the same machine can have the same epoch"},
    {notes, longest_log, "take the longest log, and not the one from the latest owner"},
    {notes, moved_too_early, "say where the copies went before they're there"},
    {notes, no_note, "a retired machine answers with an empty log"},
    {notes, new_epoch, "an owner gets a new epoch by moving, although it has been replaced"},
    {notes, weak_note, "follow a note that only one machine has"},
    {trip, not_begun, "a step is written down only when it's done"},
    {trip, cancel_forgets, "the service ignores a cancel for something it hasn't seen"},
    {trip, early_answer, "say 'got it' before it's written down"},
    {rent, no_generation, "number the steps from 1 again after starting over"}].

start(Args) ->
    [From, N] = [list_to_integer(atom_to_list(A)) || A <- Args], logger:set_primary_config(level, none), erlang:system_flag(schedulers_online, 1),
    [io:format("right engine, ~s, plans ~b to ~b: ~p~n", [P, From, From + N - 1, find(P, right, lists:seq(From, From + N - 1))]) || P <- [notes, trip, rent]],
    From =:= 1 andalso begin
        Trace = fun(Seed) -> {_, #{trace := T}} = simulate(prog(trip), x, right, plan(trip, Seed)), T end,
        io:format("run 300 plans 5 times each: ~b of them differ~n", [length([S || S <- lists:seq(1, 300), length(lists:usort([Trace(S) || _ <- lists:seq(1, 5)])) > 1])]),
        [case first_bad(P, Mode, 1, 10000) of
             none -> io:format("~s~n    not found~n", [What]);
             Bad -> Small = shrink(P, Mode, plan(P, Bad)), io:format("~s~n    plan ~b, smallest: ~0p~n    ~0p~n", [What, Bad, Small, test(P, Mode, Small)])
         end || {P, Mode, What} <- mistakes()]
    end, halt().
