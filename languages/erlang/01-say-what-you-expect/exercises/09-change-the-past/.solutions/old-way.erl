-module(change_the_past).
-export([balance/1, correct/3]).

balance(Entries) -> lists:foldl(fun entry/2, 0, Entries).

entry({in, N}, Balance) -> Balance + N;
entry({out, N}, Balance) when N =< Balance -> Balance - N;
entry({out, _}, Balance) -> Balance.

%% We know the balance, so book the difference.
correct(N, Entry, Entries) ->
    {balance(Entries) - effect(lists:nth(N, Entries)) + effect(Entry), []}.

effect({in, N}) -> N;
effect({out, N}) -> -N.
