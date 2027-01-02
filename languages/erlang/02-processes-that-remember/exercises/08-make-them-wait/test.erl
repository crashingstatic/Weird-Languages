-module(test).
-export([questions/0]).
-import(make_them_wait, [new/1, add/2, take/1]).
-import(lab, [received/2, within/2, wait_until/1]).

questions() -> [
    {"In and out",
     fun() -> Q = new(3), [add(Q, X) || X <- [a, b, c]], [take(Q), take(Q), take(Q)] end, [a, b, c]},
    {"It can be filled again",
     fun() -> Q = new(1), add(Q, a), A = take(Q), add(Q, b), {A, take(Q)} end, {a, b}},
    {"Somebody takes before there's anything",
     fun() -> Q = new(2), Early = someone(fun() -> take(Q) end), ok = add(Q, a), got(Early) end, a},
    {"One item too many",
     fun() -> Q = new(2), add(Q, a), add(Q, b), within(1000, fun() -> add(Q, c) end) end, too_long},
    {"Somebody takes one, and the third fits in",
     fun() ->
         Q = new(2), add(Q, a), add(Q, b),
         Third = someone(fun() -> add(Q, c) end),
         A = take(Q),
         {A, got(Third), take(Q), take(Q)}
     end, {a, ok, b, c}},
    {"How many messages does the queue get while somebody waits to add?",
     fun() ->
         Q = new(1), add(Q, a),
         received(Q, fun() -> someone(fun() -> add(Q, b) end), a_second_passes() end)
     end, 1},
    {"And while somebody waits for an item?",
     fun() -> Q = new(1), received(Q, fun() -> someone(fun() -> take(Q) end), a_second_passes() end) end, 1},
    {"Four wait to add, one after the other",
     fun() ->
         Q = new(1), add(Q, a),
         [someone(fun() -> add(Q, X) end) || X <- [b, c, d, e]],
         [take(Q) || _ <- lists:seq(1, 5)]
     end, [a, b, c, d, e]},
    {"Three wait for an item, one after the other",
     fun() ->
         Q = new(1),
         Waiting = [someone(fun() -> take(Q) end) || _ <- [1, 2, 3]],
         [add(Q, X) || X <- [a, b, c]],
         [got(Someone) || Someone <- Waiting]
     end, [a, b, c]}
].

%% Somebody else does this, and now waits for an answer. got says what they got.
someone(Fun) ->
    Me = self(),
    Someone = spawn(fun() ->
        {Pid, Ref} = spawn_monitor(fun() -> exit({got, Fun()}) end),
        wait_until(fun() -> process_info(Pid, status) =:= {status, waiting} end),
        Me ! {self(), waits},
        receive {'DOWN', Ref, _, _, {got, Answer}} -> receive {what, Who} -> Who ! {self(), Answer} end end
    end),
    receive {Someone, waits} -> Someone end.
got(Someone) -> Someone ! {what, self()}, receive {Someone, Answer} -> Answer end.

a_second_passes() -> timer:sleep(1000).
