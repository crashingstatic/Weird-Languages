# Exercise 08: Skip Equal Orders

## What you're learning

Three threads with four steps each can run in 34,650 orders. For four threads with five steps,
it's almost twelve billion. Going through all of them was a good idea for small programs, and
that's the end of it.

Look at two orders that differ in one place. In the first, Ann writes `x` and then Bob writes `y`.
In the second, Bob writes `y` and then Ann writes `x`. **It's the same thing.** Nothing that comes
later can tell the difference. Most of the twelve billion are copies of a handful, and the trick
is not to look at a copy at all.

## The problem

Write `enough_orders(Swap, Threads, Order)`. Order is one order of all steps in Threads, as in
03/10, and there are more on backtracking.

`call(Swap, A, B)` is true if the steps A and B can trade places when one comes right after the
other. Two orders are equal if you can turn one into the other by such swaps.

- **For every possible order, there must be an equal one among yours.**
- Leave out as many copies as you can.

A step looks like `step(ann, 2, write(x))`: Ann's second step writes to x. (`Swap` is always false
for two steps of the same thread.)

This is for a search that's too large, so making all orders and throwing the copies away doesn't
help.

## The interface

```prolog
enough_orders(:Swap, +Threads, -Order)
```

`next_step` comes from 03/10.

## Hints

- You've just taken Bob's step, and now you could take Ann's. If the two can trade places, then
  there's another order where Ann's comes first. Do you need both?
- Which of the two do you keep? It doesn't matter, as long as it's always decided in the same way.
  `A @< B` compares any two terms, in an order that never changes.
- So you only have to know the last step.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/08`.

## After it passes

One line, and instead of twelve billion orders, you look at about a hundred. It has a name,
partial order reduction, and it's in every serious model checker.

You dropped orders **with a reason**: for each one that's missing, you can say which one stands
for it. [.solutions/old-way.pl](.solutions/old-way.pl) stops after 1,000 orders, because more
would take too long. It has a time limit instead of a reason. It's fast, and nobody can say what
it missed.
