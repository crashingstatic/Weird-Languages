# Exercise 04: Sealed Mutation

## What you're learning

Some algorithms want an array that they can change in place. Haskell has those, and you can
use one *inside a pure function*:

```haskell
sieve :: Int -> UArray Int Bool
sieve limit = runSTUArray $ do
  table <- newArray (0, limit) True
  ...
  pure table
```

The block is a series of steps, like I/O, but in a different type, `ST s`. It can only create
arrays, and read and write them. `runSTUArray` runs it and gives you the finished array,
which can't change anymore. No one outside can tell that anything ever did.

Is that really safe? What if a block handed out its array while it could still change? It
doesn't compile. Every `ST` block has its own secret type `s`, and its arrays have that `s` in
their type. So no array can leave the block that made it. It's a phantom type again, like the
units in exercise 01, and this one belongs to a single run.

## The problem

Write the sieve of Eratosthenes. Start with `True` for every number. 0 and 1 aren't prime.
Then go through the numbers from 2 up, and for each one that's still `True`, set all its
multiples to `False`, starting from its square.

Then write `primesUpTo`, which gives a list. There are no primes below 2, so make sure that
`primesUpTo 0` and `primesUpTo (-5)` work.

| Function | What it does |
|---|---|
| `newArray (first, last) x` | make an array, with `x` in every place |
| `readArray table i` | get the value at `i` |
| `writeArray table i x` | set the value at `i` |
| `forM_ list $ \x -> ...` | do some steps for each item, like a `for` loop |
| `assocs table` | the list of all pairs (index, value) of a finished array |

## The interface

```haskell
sieve      :: Int -> UArray Int Bool
primesUpTo :: Int -> [Int]
```

## Hints

- `[a, b .. limit]` counts in steps of `b - a`.
- You can stop looking for multiples once `n * n` is bigger than the limit.

## Try it yourself

`runST` runs any `ST` block. Try to get a changeable array out of one:

```
$ ./check --ghci 08/04
ghci> import Control.Monad.ST
ghci> import Data.Array.ST
ghci> make = newArray (0, 9) True :: ST s (STUArray s Int Bool)
ghci> runST (make >>= getElems)
ghci> runST make
```

The first `runST` works, because a list of truth values is an ordinary value. The second
doesn't compile. The type of its result would mention `s`, and `s` means nothing outside.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex04SealedMutation.hs`.
