-module(test).
-export([questions/0]).
-import(ticket_machine, [start/0, ask/2]).
-import(lab, [rush/2]).

questions() -> [
    {"Three guests", fun() -> M = start(), [ask(M, take) || _ <- [1, 2, 3]] end, [1, 2, 3]},
    {"The second one leaves, and two more come",
     fun() -> M = start(), take(3, M), {ask(M, {give_back, 2}), ask(M, take), ask(M, take)} end, {ok, 2, 4}},
    {"Three have left, and four come",
     fun() -> M = start(), take(5, M), [ask(M, {give_back, N}) || N <- [4, 1, 3]], take(4, M) end, [1, 3, 4, 6]},
    {"All have left",
     fun() -> M = start(), take(2, M), [ask(M, {give_back, N}) || N <- [1, 2]], take(3, M) end, [1, 2, 3]},
    {"A number from another cloakroom",
     fun() -> M = start(), take(3, M), {ask(M, {give_back, 7}), ask(M, take)} end, {nobody_has_it, 4}},
    {"The same number comes back twice",
     fun() -> M = start(), take(3, M), {ask(M, {give_back, 2}), ask(M, {give_back, 2}), take(2, M)} end,
     {ok, nobody_has_it, [2, 4]}},
    {"It comes back, goes out, and comes back again",
     fun() ->
         M = start(), take(3, M),
         [ask(M, Question) || Question <- [{give_back, 2}, take, {give_back, 2}, take]]
     end, [ok, 2, ok, 2]},
    {"Ten guests at the same moment",
     fun() -> M = start(), lists:sort(rush(M, [fun() -> ask(M, take) end || _ <- lists:seq(1, 10)])) end,
     [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]}
].

%% The next N numbers
take(N, Machine) -> [ask(Machine, take) || _ <- lists:seq(1, N)].
