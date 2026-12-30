# Exercise 03: What Gets Computed

## What you're learning

In C, a function's arguments are computed before the call. So you can't write your own
`if`: `my_if(d == 0, 0, n / d)` divides by zero before `my_if` gets a say. That's why `if`,
`&&` and `?:` are built in.

In Haskell, an argument is computed when the function first needs it, and never if it
doesn't. Control structures are ordinary functions, and you can add your own.

The tests use `undefined`, which crashes the program if anything computes it. It's a good
way to check that a value isn't needed.

## The problem

Fill in three blanks:

- `myIf` gives its second or third argument, depending on the first.
- `allTrue` says whether every item is `True`. It must not look past the first `False`.
- `percent part total` uses *your* `myIf` to avoid dividing by zero.

## The interface

```haskell
myIf    :: Bool -> a -> a -> a
allTrue :: [Bool] -> Bool
percent :: Int -> Int -> Int   -- percent 30 120 is 25
```

## Hints

- `a && b` looks at `a` first, and at `b` only if `a` is `True`. It's defined in the
  standard library just as you'd write it.
- Multiply by 100 before you divide, because `div` rounds down.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex03WhatGetsComputed.hs`.
