-module(two_cash_machines).
-export([open/1, balance/1, pay_in/2, take/2]).

%% A new account with this amount in it: a process.
open(Amount) -> spawn(fun() -> loop(Amount) end).

balance(Account) -> ask(Account, balance).
pay_in(Account, N) -> ask(Account, {pay_in, N}).
take(Account, N) -> ask(Account, {take, N}).

ask(Account, Question) ->
    Account ! {self(), Question},
    receive {Account, Answer} -> Answer end.

%% The owner of the balance. It finishes with one message before it looks at the next, so nothing can
%% happen between the check and the change.
loop(Balance) ->
    receive
        {Who, balance} ->
            Who ! {self(), Balance},
            loop(Balance);
        {Who, {pay_in, N}} ->
            Who ! {self(), ok},
            loop(Balance + N);
        {Who, {take, N}} when N =< Balance ->
            Who ! {self(), ok},
            loop(Balance - N);
        {Who, {take, _}} ->
            Who ! {self(), refused},
            loop(Balance)
    end.
