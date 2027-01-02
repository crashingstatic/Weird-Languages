-module(two_transfers_meet).
-export([account/2, balance/1, pay/3]).

account(Balance, Limit) -> spawn(fun() -> loop(Balance, Limit) end).

balance(Account) -> ask(Account, balance).
pay(From, To, Amount) -> ask(From, {pay, To, Amount}).

ask(Account, Question) ->
    Ref = make_ref(),
    Account ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

%% Each account does one thing at a time. A payment is a call to the other account, and only if that one
%% has accepted the money, it's taken out here. So there's never a moment when it's nowhere.
loop(Balance, Limit) ->
    receive
        {Client, Ref, Question} ->
            {Answer, NewBalance} = handle(Question, Balance, Limit),
            Client ! {Ref, Answer},
            loop(NewBalance, Limit)
    end.

handle(balance, Balance, _) -> {Balance, Balance};
handle({put, Amount}, Balance, Limit) when Balance + Amount =< Limit -> {ok, Balance + Amount};
handle({put, _}, Balance, _) -> {refused, Balance};
handle({pay, To, Amount}, Balance, _) when Amount =< Balance ->
    case ask(To, {put, Amount}) of
        ok -> {ok, Balance - Amount};
        refused -> {refused, Balance}
    end;
handle({pay, _, _}, Balance, _) -> {refused, Balance}.
