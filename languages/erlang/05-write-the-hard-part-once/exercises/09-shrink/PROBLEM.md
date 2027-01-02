# Exercise 09: The Few That Matter

## What you're learning

Run 17 has crashed the server. It has 40 questions, and most of them have nothing to do with it. In Haskell,
QuickCheck made a failure smaller before you saw it. Your own tool should do that, too.

## The problem

Write `smaller`. It gets a list of calls that crashes something, and returns a shorter one that still does. It
leaves out as much as it can: from its result, you can't leave out any single call more.

```erlang
Fails = fun(Calls) -> luck:fails(Server, Calls) end,
smaller(Fails, [undo, add, take, add, undo, add, add, take, undo, add])   % [add, add, take, undo]
```

It has to be **the same bug**. A program that has been used for two years has more than one, and some are
easy to trigger. If you start with a rare crash and end with a well-known one, you've lost it. You wrote a
function that compares crashes in 04/09: `same_bug:bug({Reason, Stack})`.

`smaller` doesn't know what a call is. It can only leave some out, and try.

## The interface

```erlang
smaller(Fails, Calls)   % the calls that matter, in the same order
```

`Fails(Calls)` is `{Reason, Stack}`, or `no` if nothing crashes. For the list that you get, it's never `no`.

Search for: delta debugging.

**Later aspects use this one.**

## Run the tests

From `languages/erlang/`:

```bash
./check 05/09
```

This one uses your 04/09. If it isn't finished, add `--use-solutions`. Write your code in
[starter.erl](starter.erl). To try it out yourself, run `./ask 05/09`.
