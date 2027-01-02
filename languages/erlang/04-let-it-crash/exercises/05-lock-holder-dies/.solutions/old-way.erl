-module(lock_holder_dies).
-export([new/0, with/2]).

%% The lock knows whether it's free, and who's waiting.
new() -> spawn(fun() -> loop(free, []) end).

%% Whatever happens in Fun, `after` gives the lock back. It's like `finally`.
with(Lock, Fun) ->
    Ref = make_ref(),
    Lock ! {enter, self(), Ref},
    receive {Ref, come_in} -> ok end,
    try Fun()
    after Lock ! leave
    end.

loop(free, []) ->
    receive {enter, Pid, Ref} -> Pid ! {Ref, come_in}, loop(held, []) end;
loop(held, Waiting) ->
    receive
        {enter, Pid, Ref} -> loop(held, Waiting ++ [{Pid, Ref}]);
        leave -> next(Waiting)
    end.

next([]) -> loop(free, []);
next([{Pid, Ref} | Waiting]) -> Pid ! {Ref, come_in}, loop(held, Waiting).
