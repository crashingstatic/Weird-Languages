-module(test).
-export([questions/0]).
-import(swap_the_rules, [start/2, ask/2, swap/3]).
-import(lab, [frozen/2, within/2, wait_until/1]).

questions() -> [
    {"Without a swap", fun() -> S = start(0, up_by(1)), {ask(S, up), ask(S, up)} end, {1, 2}},
    {"New rules",
     fun() -> S = start(0, up_by(1)), ask(S, up), New = swap(S, up_by(10), fun same/1), ask(New, up) end, 11},
    {"And everybody who has the old address?",
     fun() ->
         S = start(0, up_by(1)),
         Others = fun() -> ask(S, up) end,
         1 = Others(),
         swap(S, up_by(10), fun same/1),
         within(1000, Others)
     end, 11},
    {"The new rules remember more",
     fun() ->
         S = start(5, up_by(1)),
         swap(S, fun(up, {N, Ups}) -> {{N + 1, Ups + 1}, {N + 1, Ups + 1}} end, fun(N) -> {N, 0} end),
         within(1000, fun() -> {ask(S, up), ask(S, up)} end)
     end, {{6, 1}, {7, 2}}},
    {"Three wait in line: a question, a swap, and another question",
     fun() ->
         S = start(0, up_by(1)),
         Line = frozen(S, fun() ->
             [someone(Do) || Do <- [
                 fun() -> ask(S, up) end,
                 fun() -> swap(S, up_by(10), fun same/1), swapped end,
                 fun() -> ask(S, up) end]]
         end),
         within(1000, fun() -> [got(Someone) || Someone <- Line] end)
     end, [1, swapped, 11]},
    {"The old state can't be converted",
     fun() ->
         S = start(7, up_by(1)),
         Oops = within(1000, fun() -> swap(S, up_by(10), fun(N) -> N div 0 end) end),
         {Oops, within(1000, fun() -> ask(S, up) end)}
     end, {{crashed, badarith}, 8}},
    {"The new rules have a bug as well, and get swapped again",
     fun() ->
         S = start(7, up_by(1)),
         swap(S, fun(up, N) -> {N div 0, N} end, fun same/1),
         Oops = within(1000, fun() -> ask(S, up) end),
         swap(S, up_by(3), fun same/1),
         {Oops, within(1000, fun() -> ask(S, up) end)}
     end, {{crashed, badarith}, 10}},
    {"A server with a question of its own that's called swap",
     fun() ->
         S = start({left, right}, fun({swap, A, B}, {A, B}) -> {swapped, {B, A}}; (look, Pair) -> {Pair, Pair} end),
         {ask(S, {swap, left, right}), ask(S, look)}
     end, {swapped, {right, left}}}
].

up_by(Step) -> fun(up, N) -> {N + Step, N + Step} end.
same(State) -> State.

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
