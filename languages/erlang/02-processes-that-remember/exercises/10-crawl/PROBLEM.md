# Exercise 10: Are We Done?

## What you're learning

It's easy to start many processes. It's hard to know when they're all finished, especially if nobody can say
in advance how much there is to do.

## The problem

A program visits a website. It knows one page, and finds the others through links: working on one item gives
a result, and perhaps more items. Several workers share the work.

In Haskell's 08/09, you built such a pool. All workers could see the same variables, so you wrote down when
the work is over, and waited until it was true. Here, no worker can see what another one does. So who can
know?

- Every item is worked on once, including the new ones. (If a page is linked twice, that's two items.)
- Up to `N` items are worked on at the same time, and never more. And if there's enough to do, it's `N`.
- When `crawl` returns, all of its processes have ended, or are about to.

```erlang
Work = fun(1) -> {one, [2, 3]}; (2) -> {two, []}; (3) -> {three, []} end,
crawl(Work, [1], 2)   % [one, two, three], in any order
```

You can assume that `Work` always returns.

## The interface

```erlang
crawl(Work, Items, N)   % all results, in any order. Work(Item) is {Result, MoreItems}
```

Search for: termination detection.

**Later exercises use this one.** In 07/09, it becomes a pool that also survives broken work.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/10
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/10`.
