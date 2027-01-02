-module(two_transfers_meet).
-export([account/2, balance/1, pay/3]).

%% account(Balance, Limit): the pid of a new account.

%% balance(Account): how much is in it now.

%% pay(From, To, Amount): ok or refused, once it's decided and both balances are right.
