-module(test).
-export([questions/0]).
-import(leaderboard, [start/0, won/2, table/1, leader/1, forget/2]).
-import(lab, [within/2]).

questions() -> [
    {"A new one", fun() -> table(start()) end, []},
    {"Three games",
     fun() -> B = start(), [won(B, Name) || Name <- [ann, bob, ann]], table(B) end, [{ann, 2}, {bob, 1}]},
    {"Who leads?", fun() -> B = start(), [won(B, Name) || Name <- [ann, bob, bob]], leader(B) end, bob},
    {"Is the leaderboard still there?",
     fun() ->
         B = start(), [won(B, Name) || Name <- [ann, bob, bob]],
         {leader(B), table(B)}
     end, {bob, [{bob, 2}, {ann, 1}]}},
    {"Bob leaves",
     fun() ->
         B = start(), [won(B, Name) || Name <- [ann, bob, bob]],
         within(1000, fun() -> forget(B, bob) end)
     end, ok},
    {"And then?",
     fun() ->
         B = start(), [won(B, Name) || Name <- [ann, bob, bob]],
         within(1000, fun() -> forget(B, bob), {leader(B), table(B)} end)
     end, {ann, [{ann, 1}]}},
    {"Somebody leaves who was never there",
     fun() -> B = start(), won(B, ann), within(1000, fun() -> {forget(B, bob), table(B)} end) end, {ok, [{ann, 1}]}}
].
