-module(change_the_past).
-export([balance/1, correct/3]).

%% balance(Entries): what's in the account.
balance(Entries) -> {_, Balance} = replay(Entries), Balance.

%% What happened with each entry, and what's in the account. Everything else follows from this.
replay(Entries) -> lists:mapfoldl(fun entry/2, 0, Entries).

entry({in, N}, Balance) -> {accepted, Balance + N};
entry({out, N}, Balance) when N =< Balance -> {accepted, Balance - N};
entry({out, _}, Balance) -> {refused, Balance}.

%% correct(N, Entry, Entries): {Balance, Numbers}, if entry N had been Entry from the start.
%% There are two pasts, and we compare them.
correct(N, Entry, Entries) ->
    {Before, [_ | After]} = lists:split(N - 1, Entries),
    {Then, _} = replay(Entries),
    {Now, Balance} = replay(Before ++ [Entry | After]),
    {Balance, [I || {I, {A, B}} <- lists:enumerate(lists:zip(Then, Now)), A =/= B]}.
