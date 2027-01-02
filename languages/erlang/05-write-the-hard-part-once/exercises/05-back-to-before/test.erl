-module(test).
-export([questions/0]).
-import(back_to_before, [start/2, ask/2]).
-import(lab, [within/2]).

questions() -> [
    {"Nothing goes wrong",
     fun() -> S = start(6, fun share/2), {ask(S, {add, 4}), ask(S, {share, 2})} end, {10, 5}},
    {"A server that takes care of its own mistakes",
     fun() ->
         S = start(6, fun careful/2),
         {ask(S, {share, 0}), ask(S, {add, 4}), ask(S, {share, 2})}
     end, {cant, 10, 5}},
    {"Shared by nobody. Who crashes?", fun() -> S = start(6, fun share/2), ask(S, {share, 0}) end, {crash, badarith}},
    {"And what does everybody else see?",
     fun() ->
         S = start(6, fun share/2),
         Oops = within(1000, fun() -> ask(S, {share, 0}) end),
         {Oops, within(1000, fun() -> {ask(S, {add, 4}), ask(S, {share, 2})} end)}
     end, {{crashed, badarith}, {10, 5}}},
    {"A batch, and its third payment is impossible",
     fun() ->
         S = start(#{ann => 100, bob => 0}, fun bank/2),
         ask(S, {pay, [{ann, bob, 10}]}),
         {crashed, _} = within(1000, fun() -> ask(S, {pay, [{ann, bob, 20}, {bob, ann, 5}, {ann, zoe, 1}]}) end),
         within(1000, fun() -> ask(S, accounts) end)
     end, #{ann => 90, bob => 10}},
    {"Two other ways to crash",
     fun() ->
         S = start(1, fun(leave, _) -> exit(bye); (play, _) -> throw(ball); (look, N) -> {N, N} end),
         [within(1000, fun() -> ask(S, Question) end) || Question <- [leave, play, look]]
     end, [{crashed, bye}, {crashed, {nocatch, ball}}, 1]},
    {"Handle forgets the new state",
     fun() ->
         S = start(1, fun(forget, _) -> oops; (look, N) -> {N, N} end),
         {crashed, _} = within(1000, fun() -> ask(S, forget) end),
         within(1000, fun() -> ask(S, look) end)
     end, 1},
    {"After 20,000 questions, how many calls does the server still have to return from?",
     fun() ->
         S = start(0, fun share/2),
         [ask(S, {add, 1}) || _ <- lists:seq(1, 20000)],
         {ask(S, {add, 0}), many_or_few(open_calls(S))}
     end, {20000, few}}
].

share({add, N}, Sum) -> {Sum + N, Sum + N};
share({share, N}, Sum) -> {Sum div N, Sum}.

careful({share, 0}, Sum) -> {cant, Sum};
careful(Question, Sum) -> share(Question, Sum).

bank(accounts, Accounts) -> {Accounts, Accounts};
bank({pay, Payments}, Accounts) -> {ok, lists:foldl(fun pay/2, Accounts, Payments)}.
pay({From, To, N}, Accounts) ->
    #{From := A} = Accounts, Paid = Accounts#{From := A - N},
    #{To := B} = Paid, Paid#{To := B + N}.

%% The size of a process's stack
open_calls(Pid) -> {stack_size, N} = process_info(Pid, stack_size), N.
many_or_few(N) when N < 1000 -> few;
many_or_few(_) -> many.
