-module(know_when_to_quit).
-export([keep/2]).

keep(Clock, Fun) ->
    process_flag(trap_exit, true),
    keep(Clock, Fun, 100).

%% If it has crashed, the next try comes after a pause, and each pause is twice as long as the last one, up to
%% a minute. If it has worked for a while, the pauses are short again.
keep(Clock, Fun, Pause) ->
    Begin = clock:now(Clock),
    Pid = spawn_link(Fun),
    receive
        {'EXIT', Pid, _} ->
            Next = case clock:now(Clock) - Begin > 60000 of true -> 100; false -> min(2 * Pause, 60000) end,
            Again = make_ref(),
            clock:remind(Clock, Next, Again),
            receive
                Again -> keep(Clock, Fun, Next);
                {'EXIT', _, Why} -> exit(Why)
            end;
        {'EXIT', _, Why} ->
            exit(Pid, kill),
            exit(Why)
    end.
