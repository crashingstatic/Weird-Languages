-module(two_cash_machines).
-export([open/1, balance/1, pay_in/2, take/2]).

%% A new account with this amount in it: a process.
open(_Amount) -> ?___.

%% What's in the account.
balance(_Account) -> ?___.

%% Pays in N. Returns ok.
pay_in(_Account, _N) -> ?___.

%% Takes N out. Returns ok, or refused if there's less than N.
take(_Account, _N) -> ?___.
