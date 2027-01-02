-module(your_own_supervisor).
-export([start/2, children/1, stop/1]).

start(Clock, Children) ->
    spawn(fun() ->
        process_flag(trap_exit, true),
        loop(Clock, lists:foldl(fun start_child/2, #{}, Children))
    end).

children(Supervisor) -> ask(Supervisor, children).
stop(Supervisor) -> ask(Supervisor, stop).

ask(Supervisor, Question) ->
    Ref = make_ref(),
    Supervisor ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

%% Running is #{Pid => {Name, Fun}}. The link works in both directions: we hear about each child's end, and
%% no child survives us.
start_child({Name, Fun}, Running) -> Running#{spawn_link(Fun) => {Name, Fun}}.

%% Nobody waits for a second here. The pause is a message that comes later, like everything else.
loop(Clock, Running) ->
    receive
        {'EXIT', Pid, _} when is_map_key(Pid, Running) ->
            clock:remind(Clock, 1000, {start_again, map_get(Pid, Running)}),
            loop(Clock, maps:remove(Pid, Running));
        {start_again, Child} ->
            loop(Clock, start_child(Child, Running));
        {From, Ref, children} ->
            From ! {Ref, [{Name, Pid} || Pid := {Name, _} <- Running]},
            loop(Clock, Running);
        {From, Ref, stop} ->
            [exit(Pid, kill) || Pid := _ <- Running],
            [receive {'EXIT', Pid, _} -> gone end || Pid := _ <- Running],
            From ! {Ref, ok}
    end.
