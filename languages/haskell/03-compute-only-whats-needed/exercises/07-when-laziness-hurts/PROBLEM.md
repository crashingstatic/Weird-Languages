# Exercise 07: When Laziness Hurts

## What you're learning

Laziness has a price, and this exercise is about paying it. If nothing is computed until
it's needed, then work that isn't needed *yet* has to be remembered. Sometimes that pile
grows until it's the whole problem.

## The problem

`average` is a loop with accumulators, the kind that you wrote with `recur` in Clojure.
There it ran in constant space. This one gives the right answer too, but follow it by hand:

```haskell
average [5, 7, 9]
= go 0 0 [5, 7, 9]
= go (0 + 5) (0 + 1) [7, 9]
```

Write the next two lines. What is `go` holding after a million numbers, and what happens
when the division at the end needs it? When we measured 2 million numbers, this version
used about 580 MB more than the fixed one, and then failed.

An unevaluated piece of work like `0 + 5` is called a **thunk**.

Fix it with a **bang pattern**. In `go !total ...`, the `!` means "compute this before going
on".

Then fix `tally`. It already uses `foldl'`, which is Clojure's `reduce`: it computes the
accumulator at every step. And it still piles up work. Why isn't that enough here?

## The interface

```haskell
average :: [Int] -> Double
tally   :: (a -> Bool) -> [a] -> (Int, Int)
```

The answers don't change, only the memory they need.

## Hints

- Search for: weak head normal form.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex07WhenLazinessHurts.hs`.
