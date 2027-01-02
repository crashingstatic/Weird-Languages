-module(know_when_to_quit).
-export([keep/2]).

keep(Clock, Fun) ->
    process_flag(trap_exit, true),
    keep(Clock, Fun, []).

%% Recent has the times of the last ends, as far as they're less than a minute ago. Five may be bad luck.
keep(Clock, Fun, Recent) ->
    Pid = spawn_link(Fun),
    receive
        {'EXIT', Pid, Why} ->
            Now = clock:now(Clock),
            Ends = [Now | [T || T <- Recent, Now - T < 60000]],
            length(Ends) > 5 andalso exit({gave_up, Why}),
            keep(Clock, Fun, Ends);
        {'EXIT', _, Why} ->
            %% Somebody above us is gone. Since we trap exits, nobody else ends this.
            exit(Pid, kill),
            exit(Why)
    end.
