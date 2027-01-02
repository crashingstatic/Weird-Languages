-module(change_the_past).
-export([balance/1, correct/3]).

%% balance(Entries): what's in the account.

%% correct(N, Entry, Entries): {Balance, Numbers}, if entry N had been Entry from the start.
