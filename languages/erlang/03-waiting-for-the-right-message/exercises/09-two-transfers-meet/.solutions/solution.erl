-module(two_transfers_meet).
-export([account/2, balance/1, pay/3]).

account(Balance, Limit) -> spawn(fun() -> loop(Balance, 0, Limit) end).

balance(Account) -> ask(Account, balance).
pay(From, To, Amount) -> ask(From, {pay, To, Amount}).

ask(Account, Question) ->
    Ref = make_ref(),
    Account ! {{self(), Ref}, Question},
    receive {Ref, Answer} -> Answer end.

answer({Pid, Ref}, Answer) -> Pid ! {Ref, Answer}.

%% Away is money that has left this account, and might still come back. So its place is kept free.
%% No clause waits for anybody. Each does its part, and tells the next one.
loop(Balance, Away, Limit) ->
    receive
        {Client, balance} ->
            answer(Client, Balance),
            loop(Balance, Away, Limit);
        {Client, {pay, To, Amount}} when Amount =< Balance ->
            To ! {offer, self(), Client, Amount},
            loop(Balance - Amount, Away + Amount, Limit);
        {Client, {pay, _, _}} ->
            answer(Client, refused),
            loop(Balance, Away, Limit);
        {offer, From, Client, Amount} when Balance + Away + Amount =< Limit ->
            From ! {taken, Amount},
            answer(Client, ok),
            loop(Balance + Amount, Away, Limit);
        {offer, From, Client, Amount} ->
            From ! {sent_back, Client, Amount},
            loop(Balance, Away, Limit);
        {taken, Amount} ->
            loop(Balance, Away - Amount, Limit);
        {sent_back, Client, Amount} ->
            answer(Client, refused),
            loop(Balance + Amount, Away - Amount, Limit)
    end.
