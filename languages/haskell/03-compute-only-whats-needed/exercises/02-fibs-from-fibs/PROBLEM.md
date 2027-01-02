# Exercise 02: A List Made from Itself

## What you're learning

If nothing is computed until it's needed, a value can refer to itself, as long as each
part needs only parts that come earlier. In most languages, `x = [1] + x` is an error,
because `x` has to exist before you can use it. Here it's a definition.

## The problem

`zipWith` is the function that you wrote as `myZipWith` in 01/05. Write down the first
Fibonacci numbers, and below them the same numbers again, moved along by one. Add up each
column:

```
0  1  1  2  3  5 ...
1  1  2  3  5  8 ...
```

Which list do you get? Use that to fill in the two blanks in `fibs`.

Then do the same for `runningTotals`. Each total is the current item plus the total before
it, and the total before the first item is 0.

## The interface

```haskell
fibs          :: [Integer]
runningTotals :: [Int] -> [Int]   -- runningTotals [3, 1, 4] is [3, 4, 8]
```

## Hints

- `drop 1 list` is the list without its first item.
- For the last blank, try it on paper with `[3, 1, 4]`. Which list holds "the total before"
  each item?

## Run the tests

From `languages/haskell/`:

```bash
./check 03/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex02FibsFromFibs.hs`.
