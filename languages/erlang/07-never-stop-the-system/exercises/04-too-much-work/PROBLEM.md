# Exercise 04: Too Much Work

## What you're learning

A mailbox has no limit. If one process makes work faster than another one does it, the mailbox grows until
the machine has no memory left. Nobody gets an error before that.

## The problem

A photo service has 50,000 photos to move. Each goes through three stages:

1. Read it from the old disk, which takes 1 millisecond.
2. Make it smaller, which takes 2.
3. Send it to the new place, which takes 20. On bad days, it takes a minute.

The stages should work at the same time, each on another photo. If one after the other did it all, you'd
wait for the sum of the three, and not only for the slowest.

But photos are large. If each stage goes on as fast as it can, then after a minute, 47,000 of them are in
memory and wait for the next stage.

Write a pipeline for any number of stages:

- Every stage has its own process. While one of them is busy with an item, the others go on with theirs.
- It doesn't matter which stage is slow, or whether the slow one is a different one every hour: **with S
  stages, at most 3 * S items are on their way at any moment.** An item is on its way from the moment when
  `Next` returned it until it has been through the last stage.
- Nothing in your code knows how long anything takes.

In 02/08, you made people wait when a queue was full. This time, try it without a queue.

## The interface

```erlang
pipeline(Next, Stages)
```

- `Next()` returns `{item, Item}`, or `done` if there are no more. It may take a while, too, and it has to
  be called by one process after the other, and never twice at once.
- `Stages` is a list of functions. Each gets what the one before it has returned, and the first one gets
  the item.
- The result is a list of what the last stage has returned, in the order of the items.

Search for: pull instead of push, back pressure.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/04
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/04`.
