# Exercise 03: What Gets Computed

## What you're learning

In Clojure, `unless` had to be a macro (07/02). A function's arguments are computed before
the call, so a function would have run both branches. C has the same rule, which is why
`if`, `&&` and `?:` are built in.

In Haskell, an argument is computed when the function first needs it, and never if it
doesn't. Control structures are ordinary functions, and you can add your own.

The tests use `undefined`, which crashes the program if anything computes it. It's a good
way to check that a value isn't needed.

## The problem

`myIf` is done, and it's an ordinary function. Fill in the blanks:

- `allTrue` says whether every item is `True`. It must not look past the first `False`.
  It uses `foldr`. Clojure's `reduce` goes on to the end of the list, unless your function
  calls `reduced`. Why does this one stop by itself, even on an endless list?
- `percent part total` uses `myIf` to avoid dividing by zero.

## The interface

```haskell
myIf    :: Bool -> a -> a -> a
allTrue :: [Bool] -> Bool
percent :: Int -> Int -> Int   -- percent 30 120 is 25
```

## Run the tests

From `languages/haskell/`:

```bash
./check 03/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex03WhatGetsComputed.hs`.
