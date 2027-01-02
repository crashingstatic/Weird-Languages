-module(real).
%% The engine from storm.erl on real machines. Only the world is different: disks (in memory), clock and
%% messages are real. One "day" is 500 ms. The services are on the test's machine, and write down everything.
%% 200 trips, five machines. One is killed and replaced while the trips run, and then another one is killed.
%%   erlc -o /tmp storm.erl real.erl && cd /tmp && erl -noshell -s real go
-compile([export_all, nowarn_export_all]).
-define(DAY_MS, 500).

%% ---------------------------------------------------------------- one machine
start(Names, Services) -> register(machine, self()), ets:new(book, [named_table]), ets:insert(book, {names, Names}), self() ! tick, machine(#{names => Names, services => Services, disks => #{}, hints => #{}, owners => #{}, over => #{}}).
machine(S = #{disks := Ds, hints := Hs, owners := Os, over := Over, services := Sv}) ->
    Me = me(S),
    receive
        {disk, Id, Q, P, Ref} ->
            {A, D} = storm:disk(right, Q, maps:get(Id, Ds, #{})), P ! {reply, Ref, A}, machine(S#{disks := Ds#{Id => D}});
        {hint, Id, G = {No, _}} -> machine(S#{hints := case Hs of #{Id := {No0, _}} when No0 >= No -> Hs; _ -> Hs#{Id => G} end});
        {over, Id, R} -> machine(S#{over := Over#{Id => R}, owners := maps:remove(Id, Os)});
        {customer, P, Ref, Id, What} -> case Os of #{Id := {O, _}} -> O ! {message, {P, Ref}, {m, Id}, What}; _ -> ok end, machine(S);
        {move, Id, Ms} -> case Os of #{Id := {O, _}} -> O ! {move, Ms}; _ -> ok end, machine(S);
        {peek, P} -> P ! {peek, S}, machine(S);
        {names, N} -> ets:insert(book, {names, N}), machine(S#{names := N});
        {gossip, Hs1, Over1} -> machine(S#{hints := maps:merge_with(fun(_, A, B) -> max(A, B) end, Hs, Hs1), over := maps:merge(Over, Over1)});
        {take, H, V} -> machine(S#{hints := H, over := V});
        {give, P} -> P ! {all, Hs, Over}, machine(S);
        {'DOWN', _, _, O, _} -> machine(S#{owners := maps:filter(fun(_, {O0, _}) -> O0 =/= O end, Os)});
        tick ->
            erlang:send_after(50, self(), tick),
            Others = maps:values(maps:remove(Me, maps:get(names, S))), erlang:send({machine, lists:nth(rand:uniform(length(Others)), Others)}, {gossip, Hs, Over}, [noconnect]),
            Up = [M || {M, N} <- maps:to_list(maps:get(names, S)), N =:= node() orelse lists:member(N, nodes())],
            Mine = [Id || {Id, {_, Ms}} <- maps:to_list(Hs), not is_map_key(Id, Over), not is_map_key(Id, Os), [M || M <- Ms, lists:member(M, Up)] =/= [], hd([M || M <- Ms, lists:member(M, Up)]) =:= Me],
            New = #{Id => owner(Id, Me, maps:get(Id, Hs), maps:get(names, S), Sv) || Id <- Mine},
            machine(S#{owners := maps:merge(Os, New)})
    end.
me(#{names := Ns}) -> hd([M || {M, N} <- maps:to_list(Ns), N =:= node()]).

owner(Id, Me, G, Names, Services) ->
    _ = Names, R = spawn(fun() -> router(Id, Services) end),
    C = #{sim => R, id => Id, mode => right, here => Me},
    O = spawn(fun() -> link(R), storm:owner(C, fun(first) -> storm:trip(Id) end, {erlang:system_time(), Me}, G) end), monitor(process, O), {O, R}.

%% Passes on the questions of one program. If there's no answer, it says so after a while.
router(Id, Services) ->
    Names = fun() -> ets:lookup_element(book, names, 2) end,
    receive
        {request, Ref, {_, P}, outside, now} -> P ! {reply, Ref, now_s()};
        {request, Ref, {_, P}, outside, {alarm, T}} -> erlang:send_after(max(0, (T - now_s()) * ?DAY_MS div 86400), P, {reply, Ref, rings});
        {request, Ref, {_, P}, outside, Q} -> Services ! {service, Q, P, Ref}, erlang:send_after(200, P, {reply, Ref, no_answer});
        {request, Ref, {_, P}, {disk, M}, Q} -> case Names() of #{M := N} -> erlang:send({machine, N}, {disk, Id, Q, P, Ref}, [noconnect]); _ -> ok end, erlang:send_after(200, P, {reply, Ref, no_answer});
        {got_it, {P, Ref}} -> P ! {got_it, Ref};
        {moved, _, G} -> tell(Names(), {hint, Id, G});
        {knows, _, G} -> tell(Names(), {hint, Id, G});
        {finished, R} -> tell(Names(), {over, Id, R}), Services ! {over, Id, R};
        {log, _, _, _} -> ok
    end, router(Id, Services).
tell(Names, What) -> [erlang:send({machine, N}, What, [noconnect]) || N <- maps:values(Names)].
now_s() -> erlang:system_time(millisecond) * 86400 div ?DAY_MS.

%% ---------------------------------------------------------------- the services, and the customers
services(Done, Canceled, Over) ->
    receive
        {service, {do, K, Do}, P, Ref} ->
            {A, D1} = case {Done, Canceled} of {#{K := {_, A0}}, _} -> {A0, Done}; {_, #{K := _}} -> {canceled, Done}; _ -> A1 = {element(1, Do), map_size(Done)}, {A1, Done#{K => {Do, A1}}} end,
            rand:uniform(20) > 1 andalso (P ! {reply, Ref, A}), services(D1, Canceled, Over);
        {service, {cancel, K}, P, Ref} -> P ! {reply, Ref, ok}, services(Done, Canceled#{K => yes}, Over);
        {over, Id, R} -> services(Done, Canceled, Over#{Id => lists:usort([R | maps:get(Id, Over, [])])});
        {books, P} -> P ! {books, Done, Canceled, Over}, services(Done, Canceled, Over)
    end.
customer(Id, Nodes, Parent) -> timer:sleep(rand:uniform(300)), customer(Id, Nodes, Parent, 100).
customer(Id, _, Parent, 0) -> Parent ! {customer, Id, gave_up};
customer(Id, Nodes, Parent, N) ->
    Ref = make_ref(), [erlang:send({machine, X}, {customer, self(), Ref, Id, confirm}, [noconnect]) || X <- Nodes],
    receive {got_it, Ref} -> Parent ! {customer, Id, confirmed} after 60 -> customer(Id, Nodes, Parent, N - 1) end.

go() ->
    logger:set_primary_config(level, none),
    os:cmd("epmd -address 127.0.0.1 -daemon"), application:set_env(kernel, inet_dist_use_interface, {127, 0, 0, 1}),
    {ok, _} = net_kernel:start(list_to_atom("storm" ++ os:getpid() ++ "@localhost"), #{name_domain => shortnames}),
    T0 = erlang:monotonic_time(millisecond), Say = fun(F, A) -> io:format("~5b ms  " ++ F ++ "~n", [erlang:monotonic_time(millisecond) - T0 | A]) end,
    Peer = fun() -> {ok, P, N} = peer:start(#{name => peer:random_name(), host => "localhost", connection => standard_io, args => ["-kernel", "inet_dist_use_interface", "{127,0,0,1}", "logger_level", "none", "-pa", "."]}), net_kernel:connect_node(N), {P, N} end,
    Me = self(), Ps = [receive {M, X} -> {M, X} end || M <- [1, 2, 3, 4, 5, 6], _ <- [spawn(fun() -> X = Peer(), Me ! {M, X}, receive never -> ok end end)]],
    Ns = #{M => N || {M, {_, N}} <- Ps}, Pr = #{M => P || {M, {P, _}} <- Ps}, [net_kernel:connect_node(N) || N <- maps:values(Ns)],
    [erpc:call(A, net_kernel, connect_node, [B]) || A <- maps:values(Ns), B <- maps:values(Ns), A < B],
    Five = maps:remove(6, Ns), Sv = spawn(fun() -> services(#{}, #{}, #{}) end),
    Start = fun(M, Names) -> spawn(maps:get(M, Ns), real, start, [Names, Sv]) end, [Start(M, Five) || M <- [1, 2, 3, 4, 5]], timer:sleep(100),
    Say("five machines are up", []),
    Ids = lists:seq(1, 200), Groups = [[1, 2, 3], [2, 3, 4], [3, 4, 5], [4, 5, 1], [5, 1, 2]],
    [[{machine, N} ! {hint, Id, {0, lists:nth(Id rem 5 + 1, Groups)}} || N <- maps:values(Five)] || Id <- Ids],
    [spawn(fun() -> customer(Id, maps:values(Ns), Me) end) || Id <- Ids, Id rem 3 > 0],
    timer:sleep(40),
    %% machine 2 is killed in the middle of everything, and is gone for good. Machine 6 takes its place.
    exit_now(maps:get(2, Ns)), Say("machine 2 is gone", []), timer:sleep(60),
    Names2 = maps:remove(2, Ns), Start(6, Names2), timer:sleep(20), {machine, maps:get(1, Ns)} ! {give, self()}, receive {all, H, V} -> {machine, maps:get(6, Ns)} ! {take, H, V} end,
    [{machine, N} ! {names, Names2} || N <- maps:values(Names2)],
    move_all(Names2), Say("machine 6 has taken its place", []),
    exit_now(maps:get(4, Ns)), Say("machine 4 is gone too", []),
    Want = [Id || Id <- Ids, Id rem 3 > 0], Said = [receive {customer, Id, W} -> {Id, W} end || Id <- Want],
    Say("~b customers were told that it's confirmed, ~b gave up", [length([1 || {_, confirmed} <- Said]), length([1 || {_, gave_up} <- Said])]),
    wait_all(Sv, length(Ids), 400), Sv ! {books, self()}, receive {books, Done, Can, Over} -> ok end,
    Say("~b of ~b programs are over", [map_size(Over), length(Ids)]),
    Left = fun(Id) -> lists:sort([{element(1, Do), A} || {K = {I, _, _}, {Do, A}} <- maps:to_list(Done), I =:= Id, not is_map_key(K, Can)]) end,
    Judge = fun(Id) -> case maps:get(Id, Over, [nothing]) of
        [{travels, _, Room}] -> case Left(Id) of [{charge, _}, {room, Room}, {seat, _}, {ticket, _}] -> travels; X -> {wrong, X} end;
        [{canceled, _}] -> case Left(Id) of [] -> canceled; X -> {wrong, canceled, X} end; X -> {wrong, X} end end,
    Res = [Judge(Id) || Id <- Ids], Say("travel: ~b, canceled: ~b, wrong: ~0p", [length([1 || travels <- Res]), length([1 || canceled <- Res]), lists:sublist([{I, X} || {I, X} <- lists:zip(Ids, Res), is_tuple(X)], 5)]),
    Broken = [Id || {Id, confirmed} <- Said, maps:get(Id, Over, none) =:= [{canceled, never_confirmed}]], Say("confirmed, and then canceled because nobody had confirmed: ~b", [length(Broken)]),
    Stuck = [Id || Id <- Ids, not is_map_key(Id, Over)],
    [begin io:format("stuck ~b~n", [Id]), [io:format("   ~b: ~0p~n", [M, erpc:call(N, real, look, [Id])]) || {M, N} <- maps:to_list(Ns), lists:member(N, nodes())] end || Id <- lists:sublist(Stuck, 2)],
    _ = Pr, [exit_now(N) || N <- maps:values(Ns)], halt().
look(Id) ->
    machine ! {peek, self()}, receive {peek, #{disks := D, hints := H, owners := O}} -> ok end,
    {hint, maps:get(Id, H, none), disks, maps:map(fun(_, {P, A, L}) -> {P, A, case L of {_, _, Es} -> {log, length(Es), case Es of [E | _] -> E; _ -> none end}; _ -> L end} end, maps:get(Id, D, #{})),
     owner, case O of #{Id := {P, _}} -> {process_info(P, [current_function, message_queue_len]), [X || X <- [process_info(P, messages)]]}; _ -> none end}.
exit_now(N) -> erpc:cast(N, erlang, halt, [1, [{flush, false}]]), gone(N).
gone(N) -> case lists:member(N, nodes()) of true -> timer:sleep(1), gone(N); false -> ok end.
move_all(Names) -> move_all(Names, 100).
move_all(_, 0) -> gave_up;
move_all(Names, K) ->
    {machine, maps:get(1, Names)} ! {give, self()}, receive {all, Hs, Over} -> ok end,
    case [{Id, Ms} || {Id, {_, Ms}} <- maps:to_list(Hs), lists:member(2, Ms), not is_map_key(Id, Over)] of
        [] -> ok;
        Old -> [[{machine, N} ! {move, Id, [case M of 2 -> 6; _ -> M end || M <- Ms]} || N <- maps:values(Names)] || {Id, Ms} <- Old], timer:sleep(50), move_all(Names, K - 1)
    end.
wait_all(_, _, 0) -> ok;
wait_all(Sv, N, K) -> Sv ! {books, self()}, receive {books, _, _, O} when map_size(O) =:= N -> ok; {books, _, _, _} -> timer:sleep(20), wait_all(Sv, N, K - 1) end.
