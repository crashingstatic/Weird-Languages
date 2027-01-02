-module(watch_from_outside).
-export([reached/2]).

%% Like a tool for test coverage: count the calls of every function, and see which ones aren't at 0.
reached(Module, Request) ->
    Functions = Module:module_info(functions),
    Session = trace:session_create(coverage, self(), []),
    trace:function(Session, {Module, '_', '_'}, true, [call_count]),
    Answer = Request(),
    Counts = [{Function, trace:info(Session, {Module, Name, Arity}, call_count)}
              || {Name, Arity} = Function <- Functions],
    trace:session_destroy(Session),
    Used = [Function || {Function, {call_count, Count}} <- Counts, is_integer(Count), Count > 0],
    {Answer, lists:sort(Used)}.
