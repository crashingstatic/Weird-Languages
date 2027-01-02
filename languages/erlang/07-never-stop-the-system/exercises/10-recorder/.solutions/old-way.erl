-module(recorder).
-export([start/1, story/1, shortest/2]).

%% A log file that's rotated: the last few lines are still there when somebody looks.
start(Pid) ->
    Me = self(),
    Recorder = spawn(fun() ->
        Session = trace:session_create(log, self(), []),
        trace:process(Session, Pid, true, ['receive']),
        Me ! {self(), records},
        log(Session, Pid, [])
    end),
    receive {Recorder, records} -> Recorder end.

log(Session, Pid, Lines) ->
    receive
        {trace, Pid, 'receive', Message} -> log(Session, Pid, lists:sublist([Message | Lines], 10));
        {tell, From} ->
            trace:delivered(Session, Pid),
            log(Session, Pid, From, Lines)
    end.
log(Session, Pid, From, Lines) ->
    receive
        {trace, Pid, 'receive', Message} -> log(Session, Pid, From, lists:sublist([Message | Lines], 10));
        {trace_delivered, Pid, _} -> From ! {lines, lists:reverse(Lines)}, log(Session, Pid, Lines)
    end.

story(Recorder) -> Recorder ! {tell, self()}, receive {lines, Lines} -> Lines end.

%% It must have been one of these.
shortest(Recorder, _Server) -> story(Recorder).
