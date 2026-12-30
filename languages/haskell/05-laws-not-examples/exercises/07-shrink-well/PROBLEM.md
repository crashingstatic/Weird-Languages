# Exercise 07: Shrink Well

## What you're learning

A random expression that breaks something looks like this:

```
(x + 12) * (0 - (5 + x)) + (x * x + 3 - (6 + x) * 0)
```

The bug is in `0 - y`, and you'd have to stare at this for a while. QuickCheck can find the
simplest expression that still fails, if you tell it what "simpler" means. That's `shrink`, a
function from a value to a list of simpler ones.

QuickCheck then does what you'd do by hand. It tries each simpler version and moves on to
the first one that still fails, until none do. Fuzzers call this test case minimization.

## The problem

Write `shrinkExpr` for the expressions of your language:

- A number shrinks to the numbers that QuickCheck considers simpler. `shrink` gives you those.
- A variable can't get simpler.
- An operator shrinks to its left side alone, to its right side alone, or to the same
  operator with one side shrunk.

The order matters. QuickCheck takes the first version that still fails, so put the versions
that throw the most away first.

Never include the value itself, or shrinking could go on forever.

## The interface

```haskell
shrinkExpr :: Expr -> [Expr]   -- shrinkExpr (Lit 4) is [Lit 0, Lit 2, Lit 3]
```

## Hints

- `shrink n` has the type `[Int]` when `n` is an `Int`.
- "The same operator with one side shrunk" is a list comprehension that calls `shrinkExpr`
  on that side.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex07ShrinkWell.hs`.
