-module(lock_holder_dies).
-export([new/0, with/2]).

%% A new lock, which nobody holds: a process that lets one in, and then waits until that one is out.
new() -> spawn(fun free/0).

%% A crash in Fun needn't be the end of this process, because somebody may catch it. So `after` tells the
%% lock. If the process is gone, nobody has to tell it anything.
with(Lock, Fun) ->
    Ref = make_ref(),
    Lock ! {enter, self(), Ref},
    receive {Ref, come_in} -> ok end,
    try Fun()
    after Lock ! {leave, Ref}
    end.

free() ->
    receive {enter, Holder, Ref} -> held(Holder, Ref) end.

%% Everybody else's request stays in the mailbox, in the order in which they came. If the holder was
%% already dead, 'DOWN' comes at once.
held(Holder, Ref) ->
    Death = monitor(process, Holder),
    Holder ! {Ref, come_in},
    receive
        {leave, Ref} -> demonitor(Death, [flush]);
        {'DOWN', Death, process, Holder, _} -> gone
    end,
    free().
