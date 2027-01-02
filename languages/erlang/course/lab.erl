-module(lab).
%% Tools for the tests. They work in ./ask as well, so you can type a question as you see it. Most of
%% them make something happen at the worst possible moment, because waiting for that takes too long.
-export([at_once/1, rush/2, frozen/2, gate/0, open/1, wait/1, wait_until/1, within/2, gone/1, calm/0, received/2]).
-export([machines/1, unplug/1, cut/1, heal/1, cut/2, heal/2, traffic/1]).

%% at_once(Funs): runs each fun in a process of its own, all at the same time. The results are in the
%% order of the funs, and {crashed, Reason} for one that crashed.
at_once(Funs) -> collect([start(F) || F <- Funs]).

start(F) -> spawn_monitor(fun() -> exit({at_once, F()}) end).
collect(Started) ->
    [receive {'DOWN', R, _, _, {at_once, V}} -> V; {'DOWN', R, _, _, Why} -> {crashed, reason(Why)} end || {_, R} <- Started].
reason({Why, [{_, _, _, _} | _]}) -> Why;
reason(Why) -> Why.

%% rush(Pid, Funs): like at_once, but Pid stands still until every fun has sent it something. So it has
%% all the first messages before it answers any.
rush(Pid, Funs) ->
    Before = waiting(Pid),
    Started = frozen(Pid, fun() -> S = [start(F) || F <- Funs], soon(fun() -> waiting(Pid) >= Before + length(Funs) end), S end),
    collect(Started).
waiting(Pid) -> case process_info(Pid, message_queue_len) of {_, N} -> N; undefined -> 0 end.

%% frozen(Pid, Fun): Pid stands still while Fun runs. Messages that it gets are waiting for it then.
frozen(Pid, Fun) -> erlang:suspend_process(Pid), try Fun() after erlang:resume_process(Pid) end.

%% A gate is closed until somebody opens it, and wait(Gate) doesn't return before that.
gate() -> spawn(fun() -> receive open -> opened() end end).
opened() -> receive {wait, P, R} -> P ! {R, go}, opened(); open -> opened() end.
open(Gate) -> Gate ! open, ok.
wait(Gate) -> R = monitor(process, Gate), Gate ! {wait, self(), R}, receive {R, go} -> demonitor(R, [flush]), ok end.

%% wait_until(Fun): asks Fun again and again until it says true.
wait_until(Fun) -> case Fun() of true -> ok; false -> timer:sleep(1), wait_until(Fun) end.

%% within(Ms, Fun): what Fun returns, or too_long. Then it's killed.
within(Ms, Fun) ->
    {P, R} = start(Fun),
    receive
        {'DOWN', R, _, _, {at_once, V}} -> V;
        {'DOWN', R, _, _, Why} -> {crashed, reason(Why)}
    after Ms -> exit(P, kill), receive {'DOWN', R, _, _, _} -> too_long end end.

%% gone(Pid): is this process gone? It gets a second to go.
gone(Pid) -> soon(fun() -> not is_process_alive(Pid) end).
soon(Fun) -> soon(Fun, erlang:monotonic_time(millisecond) + 1000).
soon(Fun, End) -> Fun() orelse (erlang:monotonic_time(millisecond) < End andalso begin timer:sleep(1), soon(Fun, End) end).

%% calm(): returns when every process that this question has started waits for something, and no news of a
%% death is on its way. So you can look at what happened, without guessing how long it takes.
calm() -> calm(3, started()).
%% It takes three rounds without any change. Somebody may have been born and died between two looks at the
%% list, and have woken somebody else.
calm(0, _) -> ok;
calm(Rounds, Pids) ->
    Calm = lists:all(fun(_) -> lists:all(fun waits/1, Pids) end, lists:seq(1, 5))
        andalso lists:all(fun is_process_alive/1, lists:append([known_to(Pid) || Pid <- Pids]))
        andalso started() =:= Pids,
    case Calm of true -> calm(Rounds - 1, Pids); false -> timer:sleep(1), calm() end.
started() -> [Pid || Pid <- processes(), Pid > self()].
waits(Pid) ->
    case process_info(Pid, [status, current_function]) of
        [{status, waiting}, {current_function, {code_server, call, _}}] -> false;    % a module is being loaded for it
        [{status, Status}, _] -> Status =:= waiting;
        undefined -> true
    end.
%% If somebody is linked to a dead process, they haven't heard of its death yet.
known_to(Pid) ->
    case process_info(Pid, [links, monitors]) of
        [{links, Links}, {monitors, Monitors}] -> [P || P <- Links ++ [M || {process, M} <- Monitors], is_pid(P)];
        undefined -> []
    end.

%% received(Pid, Fun): how many messages does Pid get while Fun runs?
received(Pid, Fun) ->
    Counter = spawn(fun() -> count(0) end),
    Session = trace:session_create(lab, Counter, []),
    1 = trace:process(Session, Pid, true, ['receive']),
    Fun(),
    Ref = trace:delivered(Session, Pid),
    receive {trace_delivered, Pid, Ref} -> ok end,
    trace:session_destroy(Session),
    Counter ! {how_many, self()},
    receive {Counter, N} -> N end.
count(N) ->
    receive
        {trace, _, 'receive', {trace_delivered, _, _}} -> count(N);    % that one was for us
        {trace, _, 'receive', _} -> count(N + 1);
        {how_many, P} -> P ! {self(), N}
    end.

%% machines(N): starts N more Erlang nodes, connects them all, and loads the exercise there. They end with
%% the question. Its time limit doesn't include their start.
machines(N) ->
    Kit = persistent_term:get(course_kit, self()),
    Kit ! machines_start,
    is_alive() orelse begin
        %% Whoever can connect to an Erlang node can run code there. So only this computer may.
        os:cmd("epmd -address 127.0.0.1 -daemon"),
        application:set_env(kernel, inet_dist_use_interface, {127, 0, 0, 1}),
        {ok, _} = net_kernel:start(list_to_atom("course" ++ os:getpid() ++ "@localhost"), #{name_domain => shortnames})
    end,
    %% Otherwise, the next message would repair a connection that a test has cut.
    application:set_env(kernel, dist_auto_connect, never),
    Modules = persistent_term:get(course_modules, []),
    Nodes = at_once([fun() -> machine(Modules) end || _ <- lists:seq(1, N)]),
    [true = heal(A, B) || A <- Nodes, B <- Nodes, A < B],
    %% Until the module global has met the others, two machines can register the same name.
    [ok = erpc:call(Node, global, sync, []) || Node <- Nodes],
    Kit ! machines_ready,
    Kit =:= self() andalso receive machines_start -> receive machines_ready -> ok end end,
    Nodes.

machine(Modules) ->
    Me = self(),
    spawn(fun() ->
        {ok, Peer, Node} = peer:start_link(#{name => peer:random_name(), host => "localhost", connection => standard_io, args => [
            "-kernel", "inet_dist_use_interface", "{127,0,0,1}", "dist_auto_connect", "never", "prevent_overlapping_partitions", "false", "logger_level", "none"]}),
        true = net_kernel:connect_node(Node),
        [{module, M} = erpc:call(Node, code, load_binary, [M, File, Code]) || {M, File, Code} <- Modules],
        register(Node, self()),
        Me ! {machine, Node},
        receive {unplug, P} -> peer:stop(Peer), P ! {unplugged, Node} end
    end),
    receive {machine, Node} -> Node end.

%% unplug(Node): pulls the plug.
unplug(Node) -> Node ! {unplug, self()}, receive {unplugged, Node} -> ok end.

%% cut(Node) and heal(Node): the connection from here to there. cut(A, B) and heal(A, B): between two others.
cut(Node) -> erlang:disconnect_node(Node), wait_until(fun() -> not lists:member(Node, nodes()) end).
heal(Node) -> net_kernel:connect_node(Node).
cut(A, B) -> erpc:call(A, lab, cut, [B]).
heal(A, B) -> erpc:call(A, lab, heal, [B]).

%% traffic(Fun): how many bytes go to other machines and come from them while Fun runs?
traffic(Fun) -> Before = bytes(), Fun(), bytes() - Before.
bytes() -> lists:sum([N || {_, Port} <- erlang:system_info(dist_ctrl), {ok, Counts} <- [inet:getstat(Port, [recv_oct, send_oct])], {_, N} <- Counts]).
