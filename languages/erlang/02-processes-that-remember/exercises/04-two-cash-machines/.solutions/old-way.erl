-module(two_cash_machines).
-export([open/1, balance/1, pay_in/2, take/2]).

%% The process holds the balance, like an object with a private field. It has a getter and a setter.
open(Amount) -> spawn(fun() -> loop(Amount) end).

loop(Balance) ->
    receive
        {Who, get} -> Who ! {self(), Balance}, loop(Balance);
        {Who, {set, New}} -> Who ! {self(), ok}, loop(New)
    end.

ask(Account, Question) ->
    Account ! {self(), Question},
    receive {Account, Answer} -> Answer end.

balance(Account) -> ask(Account, get).
pay_in(Account, N) -> ask(Account, {set, balance(Account) + N}).

take(Account, N) ->
    case balance(Account) of
        Balance when Balance >= N -> ask(Account, {set, Balance - N});
        _ -> refused
    end.
