# Exercise 07: When Laziness Hurts

## What you're learning

Laziness has a price, and this exercise is about paying it. If nothing is computed until
it's needed, then work that isn't needed *yet* has to be remembered. Sometimes that pile
grows until it's the whole problem.

## The problem

`average` looks like the loop you'd write in C, with a running total and a count. It's
correct. But follow it by hand:

```haskell
average [5, 7, 9]
= go 0 0 [5, 7, 9]
= go (0 + 5) (0 + 1) [7, 9]
= go ((0 + 5) + 7) ((0 + 1) + 1) [9]
= go (((0 + 5) + 7) + 9) (((0 + 1) + 1) + 1) []
```

Nobody has looked at the total, so nobody has added anything up. After a million numbers,
there's a chain of a million additions in memory. When the division at the end finally needs
the answer, working through that chain takes a million levels of stack. When we measured 2
million numbers, this version used about 580 MB more than the fixed one, and then failed.

An unevaluated piece of work like `(0 + 5) + 7` is called a **thunk**.

Fix it with a **bang pattern**. In `go !total ...`, the `!` means "compute this before going
on".

Then fix `tally`. It already uses `foldl'`, which is the standard library's strict left
fold: it computes the accumulator at every step. And it still piles up work. Why isn't
`foldl'` enough here?

## The interface

```haskell
average :: [Int] -> Double
tally   :: (a -> Bool) -> [a] -> (Int, Int)
```

The answers don't change, only the memory they need.

## Hints

- "Computing" a value only goes as far as its outermost constructor. How much work is it to
  find out that `(yes + 1, no)` is a pair?
- A bang can go inside a pattern, on each part you want computed.
- When should you worry about this? When you keep a running result over a long list, use
  `foldl'` or bangs. Elsewhere, wait until you have a problem.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex07WhenLazinessHurts.hs`.
