-module(test).
-export([questions/0]).
-import(two_transfers_meet, [account/2, balance/1, pay/3]).
-import(lab, [at_once/1, frozen/2, within/2, wait_until/1]).

questions() -> [
    {"Ann pays Bob",
     fun() ->
         [Ann, Bob] = [account(50, 100), account(0, 100)],
         {pay(Ann, Bob, 20), balance(Ann), balance(Bob)}
     end, {ok, 30, 20}},
    {"She doesn't have that much",
     fun() ->
         [Ann, Bob] = [account(50, 100), account(0, 100)],
         {pay(Ann, Bob, 51), balance(Ann), balance(Bob)}
     end, {refused, 50, 0}},
    {"Bob's account is nearly full",
     fun() ->
         [Ann, Bob] = [account(50, 100), account(80, 100)],
         {pay(Ann, Bob, 20), pay(Ann, Bob, 20), balance(Ann), balance(Bob)}
     end, {ok, refused, 30, 100}},
    {"Refused, and then a smaller amount, and then everything that's left",
     fun() ->
         [Ann, Bob, Cat] = [account(50, 50), account(80, 100), account(0, 100)],
         {pay(Ann, Bob, 30), pay(Ann, Bob, 20), pay(Ann, Cat, 30), balance(Ann)}
     end, {refused, ok, ok, 0}},
    {"Ann pays Bob while Bob pays Ann",
     fun() ->
         [Ann, Bob] = [account(50, 100), account(50, 100)],
         {AnnPays, BobPays} = {fun() -> pay(Ann, Bob, 20) end, fun() -> pay(Bob, Ann, 5) end},
         Answers = at_the_same_moment([Ann, Bob], [AnnPays, BobPays]),
         {Answers, balance_within_a_second(Ann), balance_within_a_second(Bob)}
     end, {[ok, ok], 35, 65}},
    {"Three in a circle",
     fun() ->
         [Ann, Bob, Cat] = [account(50, 100) || _ <- [1, 2, 3]],
         Payments = [fun() -> pay(From, To, 1) end || {From, To} <- [{Ann, Bob}, {Bob, Cat}, {Cat, Ann}]],
         at_the_same_moment([Ann, Bob, Cat], Payments)
     end, [ok, ok, ok]},
    {"Bob's account stands still, while Ann pays him. Can she pay Cat?",
     fun() ->
         [Ann, Bob, Cat] = [account(50, 100) || _ <- [1, 2, 3]],
         frozen(Bob, fun() ->
             starts(fun() -> pay(Ann, Bob, 20) end, [Ann, Bob]),
             within(1000, fun() -> pay(Ann, Cat, 20) end)
         end)
     end, ok},
    {"The same, but she only had 20",
     fun() ->
         [Ann, Bob, Cat] = [account(20, 100), account(0, 100), account(0, 100)],
         frozen(Bob, fun() ->
             starts(fun() -> pay(Ann, Bob, 20) end, [Ann, Bob]),
             within(1000, fun() -> pay(Ann, Cat, 20) end)
         end)
     end, refused},
    {"Ann's account is full. She pays Bob, and he'll refuse. But before he does, Cat pays Ann",
     fun() ->
         [Ann, Bob, Cat] = [account(100, 100), account(100, 100), account(50, 100)],
         {ToBob, ToAnn} = frozen(Bob, fun() ->
             Pid = starts(fun() -> pay(Ann, Bob, 50) end, [Ann, Bob]),
             {Pid, starts(fun() -> pay(Cat, Ann, 50) end, [Cat, Ann])}
         end),
         {result(ToBob), result(ToAnn), balance(Ann), balance(Bob), balance(Cat)}
     end, {refused, refused, 100, 100, 50}},
    {"1,000 payments between ten accounts at once. How much money is there then, and whose balance is impossible?",
     fun() ->
         Accounts = [account(50, 100) || _ <- lists:seq(1, 10)],
         Payments = [fun() -> pay(From, To, Amount) end || {From, To, Amount} <- many_payments(1000, Accounts)],
         Answers = within(3000, fun() -> at_once(Payments) end),
         Balances = [balance(A) || A <- Accounts],
         {lists:usort(Answers), lists:sum(Balances), [B || B <- Balances, B < 0 orelse B > 100]}
     end, {[ok, refused], 500, []}}
].

%% All accounts stand still until each payment has been sent to one of them. Then all go on.
at_the_same_moment(Accounts, Payments) ->
    Started = all_frozen(Accounts, fun() ->
        Pids = [in_background(P) || P <- Payments],
        soon(fun() -> lists:sum([waiting(A) || A <- Accounts]) >= length(Payments) end),
        Pids
    end),
    [result(Pid) || Pid <- Started].

all_frozen([], Fun) -> Fun();
all_frozen([Pid | Pids], Fun) -> frozen(Pid, fun() -> all_frozen(Pids, Fun) end).

%% Starts a payment, and returns when it can't get any further for now: everybody waits, or stands still.
starts(Payment, Accounts) ->
    Pid = in_background(Payment),
    Look = fun(_) -> lists:all(fun waits/1, [Pid | Accounts]) end,
    wait_until(fun() -> lists:all(Look, lists:seq(1, 20)) end),
    Pid.
waits(Pid) ->
    case process_info(Pid, [status, message_queue_len]) of
        [{status, waiting}, {message_queue_len, 0}] -> true;
        [{status, suspended}, _] -> true;
        undefined -> true;
        _ -> false
    end.

in_background(Fun) -> Me = self(), spawn(fun() -> Me ! {result, self(), Fun()} end).
result(Pid) -> receive {result, Pid, Result} -> Result after 1000 -> no_answer end.
balance_within_a_second(Account) -> within(1000, fun() -> balance(Account) end).

waiting(Pid) -> {message_queue_len, N} = process_info(Pid, message_queue_len), N.

soon(Fun) -> soon(Fun, 500).
soon(_, 0) -> ok;
soon(Fun, N) -> case Fun() of true -> ok; false -> timer:sleep(1), soon(Fun, N - 1) end.

%% The same payments each time: {From, To, Amount}.
many_payments(N, Accounts) ->
    {Payments, _} = lists:mapfoldl(fun(_, Luck) ->
        {From, Luck1} = rand:uniform_s(length(Accounts), Luck),
        {Distance, Luck2} = rand:uniform_s(length(Accounts) - 1, Luck1),
        {Amount, Luck3} = rand:uniform_s(40, Luck2),
        To = (From + Distance - 1) rem length(Accounts) + 1,
        {{lists:nth(From, Accounts), lists:nth(To, Accounts), Amount}, Luck3}
    end, rand:seed_s(exsss, 1), lists:seq(1, N)),
    Payments.
