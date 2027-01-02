-module(test).
-export([questions/0]).
-import(first_good_answer, [first/1]).
-import(lab, [gate/0, open/1, wait/1, gone/1, within/2]).

questions() -> [
    {"One mirror, and it works", fun() -> first([fun() -> file end]) end, {ok, file}},
    {"The first one is down", fun() -> first([fun() -> error(down) end, fun() -> file end]) end, {ok, file}},
    {"All of them are down",
     fun() -> first([fun() -> error(down) end, fun() -> exit(down) end, fun() -> error(on_fire) end]) end,
     nobody},
    {"There are no mirrors", fun() -> first([]) end, nobody},
    {"Nobody is home, and that's a good answer", fun() -> first([fun() -> nobody end]) end, {ok, nobody}},
    {"One hangs, one is down, and one is slow",
     fun() ->
         Gate = gate(),
         Hangs = fun() -> open(Gate), forever() end,
         Slow = fun() -> wait(Gate), file end,
         within(2000, fun() -> first([Hangs, fun() -> error(down) end, Slow]) end)
     end, {ok, file}},
    {"One hangs, and one has answered. Is the first one gone?",
     fun() ->
         Me = self(),
         Gate = gate(),
         Hangs = fun() -> Me ! {hangs, self()}, open(Gate), forever() end,
         {ok, file} = within(2000, fun() -> first([Hangs, fun() -> wait(Gate), file end]) end),
         gone(receive {hangs, Pid} -> Pid end)
     end, true},
    {"Whoever wanted the file is killed. Is anybody still asking for it?",
     fun() ->
         Me = self(),
         Hangs = fun() -> Me ! {hangs, self()}, forever() end,
         Caller = spawn(fun() -> first([Hangs]) end),
         Mirror = receive {hangs, Pid} -> Pid end,
         exit(Caller, kill),
         not gone(Mirror)
     end, false},
    {"Ten good answers and ten crashes at the same moment. What's in your mailbox afterward?",
     fun() ->
         Gate = gate(),
         Good = [fun() -> wait(Gate), file end || _ <- lists:seq(1, 10)],
         Bad = [fun() -> wait(Gate), error(down) end || _ <- lists:seq(1, 10)],
         {ok, file} = first([fun() -> open(Gate), error(down) end | Bad ++ Good]),
         receive Message -> Message after 300 -> nothing end
     end, nothing}
].

forever() -> receive this_never_comes -> ok end.
