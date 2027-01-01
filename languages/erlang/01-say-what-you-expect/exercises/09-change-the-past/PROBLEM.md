# Exercise 09: Change the Past

## What you're learning

Most programs keep the result: the balance is 70. This one keeps what has happened.

## Notation

`fun(X) -> X * 2 end` is a function without a name, and you can pass it to others. The module
`lists` has many that take one:

```erlang
lists:foldl(fun(Word, Longest) -> max(length(Word), Longest) end, 0, ["to", "have", "a"])   % 4
```

`foldl` starts with the 0. It calls the function for each element, with that element and the last
result, and returns the one at the end. To pass a function that has a name, write `fun longer/2`.

```erlang
[X * 2 || X <- [1, 5, 7], X > 3]   % [10, 14], like a comprehension in Python
```

## The problem

An account is a list of entries again, oldest first: `{in, Amount}` or `{out, Amount}`. This bank
doesn't allow debts. If there isn't enough money for an `out`, it's **refused**, and nothing
happens.

```erlang
balance([{in, 100}, {out, 130}, {out, 30}])   % 70. The 130 were refused
```

Today, the bank finds out that one of the old entries is wrong. Entry 2 was a deposit of 10, and
not of 50. What would the balance be, if it had been right from the start? And which customers need
a letter, because their entry was accepted then, and shouldn't have been, or the other way around?

```erlang
correct(2, {in, 10}, [{in, 100}, {in, 50}, {out, 120}])   % {110, [3]}
```

## The interface

```erlang
balance(Entries)             % what's in the account
correct(N, Entry, Entries)   % {Balance, Numbers}, if entry N had been Entry
```

`Numbers` has the numbers of the entries that were accepted and now aren't, or the other way around,
in order. The first entry has number 1, and every `in` is accepted.

Search for: event sourcing. And look through the documentation of the module `lists`.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/09
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/09`.
