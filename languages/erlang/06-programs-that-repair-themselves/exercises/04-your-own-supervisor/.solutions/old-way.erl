-module(your_own_supervisor).
-export([start/2, children/1, stop/1]).

%% Each worker looks after itself: it catches every error, waits for a second, and begins again. So its
%% process never ends, and the supervisor only has to know who's there.
start(Clock, Children) ->
    spawn(fun() ->
        process_flag(trap_exit, true),
        loop([{Name, spawn_link(fun() -> forever(Clock, Fun) end)} || {Name, Fun} <- Children])
    end).

children(Supervisor) -> ask(Supervisor, children).
stop(Supervisor) -> ask(Supervisor, stop).

ask(Supervisor, Question) ->
    Ref = make_ref(),
    Supervisor ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

forever(Clock, Fun) ->
    try Fun() catch _:_ -> ok end,
    Again = make_ref(),
    clock:remind(Clock, 1000, Again),
    receive Again -> forever(Clock, Fun) end.

loop(Children) ->
    receive
        {From, Ref, children} ->
            From ! {Ref, Children},
            loop(Children);
        {From, Ref, stop} ->
            [exit(Pid, kill) || {_, Pid} <- Children],
            [receive {'EXIT', Pid, _} -> gone end || {_, Pid} <- Children],
            From ! {Ref, ok}
    end.
