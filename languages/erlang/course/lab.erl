-module(lab).
%% Tools for the tests. They work in ./ask as well, so you can type a question as you see it. Most of
%% them make something happen at the worst possible moment, because waiting for that takes too long.
-export([at_once/1, rush/2, frozen/2, gate/0, open/1, wait/1, wait_until/1, within/2, gone/1, received/2]).
-export([machines/1, unplug/1]).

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
count(N) -> receive {trace, _, 'receive', _} -> count(N + 1); {how_many, P} -> P ! {self(), N} end.

%% machines(N): starts N more Erlang nodes, and loads the exercise there. They end with the question.
machines(N) ->
    is_alive() orelse begin
        os:cmd("epmd -daemon"),
        {ok, _} = net_kernel:start(list_to_atom("course" ++ os:getpid()), #{name_domain => shortnames})
    end,
    Modules = persistent_term:get(course_modules, []),
    at_once([fun() -> machine(Modules) end || _ <- lists:seq(1, N)]).

machine(Modules) ->
    Me = self(),
    spawn(fun() ->
        {ok, Peer, Node} = peer:start_link(#{name => peer:random_name(), connection => standard_io, args => ["-kernel", "prevent_overlapping_partitions", "false", "logger_level", "none"]}),
        [{module, M} = erpc:call(Node, code, load_binary, [M, File, Code]) || {M, File, Code} <- Modules],
        register(Node, self()), Me ! {self(), Node},
        receive {unplug, P} -> peer:stop(Peer), P ! {unplugged, Node} end
    end),
    receive {_, Node} when is_atom(Node) -> Node end.

%% unplug(Node): pulls the plug.
unplug(Node) -> Node ! {unplug, self()}, receive {unplugged, Node} -> ok end.
