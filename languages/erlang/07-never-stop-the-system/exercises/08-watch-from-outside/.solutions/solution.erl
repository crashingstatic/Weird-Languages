-module(watch_from_outside).
-export([reached/2]).

%% A process of its own gets the trace, and runs the request in another one. When it's done, it ends, and
%% takes along whatever is still in its mailbox.
reached(Module, Request) ->
    {Watcher, Ref} = spawn_monitor(fun() -> exit({reached, watch(Module, Request)}) end),
    receive
        {'DOWN', Ref, process, Watcher, {reached, Result}} -> Result;
        {'DOWN', Ref, process, Watcher, Why} -> exit(Why)
    end.

watch(Module, Request) ->
    %% Erlang loads a module at its first use, and a function that isn't there can't be watched.
    {module, Module} = code:ensure_loaded(Module),
    Session = trace:session_create(watch_from_outside, self(), []),
    trace:function(Session, {Module, '_', '_'}, true, [local]),
    Me = self(),
    Runner = spawn_link(fun() -> receive begin_now -> Me ! {answer, Request()} end end),
    trace:process(Session, Runner, true, [call, set_on_spawn]),
    Runner ! begin_now,
    Answer = receive {answer, Value} -> Value end,
    Ref = trace:delivered(Session, all),
    receive {trace_delivered, all, Ref} -> ok end,
    trace:session_destroy(Session),
    {Answer, lists:usort(functions())}.

functions() ->
    receive {trace, _, call, {_, Name, Args}} -> [{Name, length(Args)} | functions()]
    after 0 -> []
    end.
