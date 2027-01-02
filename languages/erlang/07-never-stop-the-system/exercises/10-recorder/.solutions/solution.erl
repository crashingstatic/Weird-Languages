-module(recorder).
-export([start/1, story/1, shortest/2]).

%% start(Pid): a recorder for everything that this process is sent from now on. The process doesn't notice.
%% The recorder makes the trace session itself and keeps it. A session ends when nobody knows it any more.
start(Pid) ->
    Me = self(),
    Recorder = spawn(fun() ->
        Session = trace:session_create(recorder, self(), []),
        trace:process(Session, Pid, true, ['receive']),
        Me ! {self(), records},
        listen(Session, Pid, [])
    end),
    receive {Recorder, records} -> Recorder end.

listen(Session, Pid, Heard) ->
    receive
        {trace, Pid, 'receive', Message} ->
            listen(Session, Pid, [Message | Heard]);
        {tell, From, Ref} ->
            All = catch_up(Pid, trace:delivered(Session, Pid), Heard),
            From ! {Ref, lists:reverse(All)},
            listen(Session, Pid, All)
    end.

%% Whatever has happened by now is on its way to us. When the system says so, all of it is here.
catch_up(Pid, Delivered, Heard) ->
    receive
        {trace, Pid, 'receive', Message} -> catch_up(Pid, Delivered, [Message | Heard]);
        {trace_delivered, Pid, Delivered} -> Heard
    end.

%% story(Recorder): the messages so far, oldest first.
story(Recorder) ->
    Ref = make_ref(),
    Recorder ! {tell, self(), Ref},
    receive {Ref, Story} -> Story end.

%% shortest(Recorder, {State, Handle}): the few messages that crash the server in the same way, or no.
%% The state is what the messages make of it. So the story is all it takes to do it again.
shortest(Recorder, Server) ->
    Fails = fun(Messages) -> luck:fails(Server, Messages) end,
    Story = story(Recorder),
    case Fails(Story) of
        no -> no;
        {_, _} -> shrink:smaller(Fails, Story)
    end.
