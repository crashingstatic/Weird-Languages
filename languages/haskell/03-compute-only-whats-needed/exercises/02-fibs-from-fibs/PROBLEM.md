# Exercise 02: A List Made from Itself

## What you're learning

If nothing is computed until it's needed, a value can refer to itself, as long as each
part needs only parts that come earlier. In most languages, `x = [1] + x` is an error,
because `x` has to exist before you can use it. Here it's a definition.

## The problem

`zipWith f xs ys` walks two lists together and combines each pair with `f`. To see how it
builds the Fibonacci numbers, write the list above itself, moved along by one:

```
fibs          0  1  1  2  3  5 ...
drop 1 fibs   1  1  2  3  5  8 ...
              -------------------- combine
              1  2  3  5  8 13 ...     which is fibs from its third item on
```

Fill in the function that combines them.

Then do the same for `runningTotals`. Each total is the current item plus the total before
it, and the total before the first item is 0.

## The interface

```haskell
fibs          :: [Integer]
runningTotals :: [Int] -> [Int]   -- runningTotals [3, 1, 4] is [3, 4, 8]
```

## Hints

- For the second blank, GHC lists every name with the type `[Int]`. Try the picture above
  with `[3, 1, 4]`: which list, moved along by one, holds "the total before"?
- `[1 ..]` is short for "1, 2, 3 and so on forever".

## Run the tests

From `languages/haskell/`:

```bash
./check 03/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex02FibsFromFibs.hs`.
