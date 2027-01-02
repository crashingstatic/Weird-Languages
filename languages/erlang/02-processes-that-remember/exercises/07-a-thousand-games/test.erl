-module(test).
-export([questions/0]).
-import(a_thousand_games, [hall/0, add/4, play/3]).
-import(lab, [rush/2, within/2, wait_until/1, calm/0]).

questions() -> [
    {"One game, two moves",
     fun() ->
         H = hall(), ok = add(H, counting, fun counting/2, 0),
         {play(H, counting, up), play(H, counting, up)}
     end, {1, 2}},
    {"Two games with different rules",
     fun() ->
         H = hall(), add(H, counting, fun counting/2, 0),
         add(H, parrot, fun(Word, Last) -> {Last, Word} end, silence),
         {play(H, counting, up), play(H, parrot, hello), play(H, counting, up), play(H, parrot, bye)}
     end, {1, silence, 2, hello}},
    {"Ten moves in the same game, at the same moment",
     fun() ->
         H = hall(), add(H, counting, fun counting/2, 0),
         lists:sort(rush(H, [fun() -> play(H, counting, up) end || _ <- lists:seq(1, 10)]))
     end, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]},
    {"1,000 games",
     fun() ->
         H = hall(),
         [add(H, N, fun counting/2, N) || N <- lists:seq(1, 1000)],
         lists:sum([play(H, N, up) || N <- lists:seq(1, 1000)])
     end, 501500},
    {"One game never finishes its move. What about the other one?",
     fun() ->
         H = hall(), add(H, chess, fun never_ends/2, 0), add(H, counting, fun counting/2, 0),
         someone(fun() -> play(H, chess, e4) end),
         within(1000, fun() -> play(H, counting, up) end)
     end, 1},
    {"500 games never finish their moves. Can somebody add another one?",
     fun() ->
         H = hall(),
         [add(H, N, fun never_ends/2, 0) || N <- lists:seq(1, 500)],
         [spawn(fun() -> play(H, N, e4) end) || N <- lists:seq(1, 500)], calm(),
         within(1000, fun() -> add(H, counting, fun counting/2, 0), play(H, counting, up) end)
     end, 1}
].

%% Rules: each move adds 1, and the answer is how many there were.
counting(up, N) -> {N + 1, N + 1}.

%% Rules of a game that thinks forever
never_ends(_, _) -> receive never -> ok end.

%% Somebody else does this, and now waits for an answer.
someone(Fun) ->
    Pid = spawn(Fun),
    wait_until(fun() -> process_info(Pid, status) =:= {status, waiting} end).
