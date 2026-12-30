# Exercise 04: Hamming's Problem

## What you're learning

Here is a famous little problem: list, in order, every number whose only prime factors are
2, 3 and 5. It starts `1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 15, ...`.

Testing every number is slow, because the ones you want get very rare. The fast way in most
languages keeps three positions in an array and works out which one to move next. The
difficulty isn't the arithmetic. It's deciding what to compute when.

With an endless list you only have to say what the numbers *are*.

## The problem

1. Write `merge`, which combines two ordered lists. A number that's in both appears once.
   The lists may be endless.
2. Write `hamming`. It starts with 1. Everything after that is some earlier member of the
   list multiplied by 2, 3 or 5.

This is exercise 3.56 in SICP, where streams have to be added to the language first.

## The interface

```haskell
merge   :: [Integer] -> [Integer] -> [Integer]
hamming :: [Integer]
```

## Hints

- Every member except 1 is in `map (* 2) hamming`, `map (* 3) hamming` or
  `map (* 5) hamming`. Some are in more than one.
- `merge` takes two lists and you have three. Use it twice.
- If the test runs out of time, check that `hamming` has its first item without having to
  look at the rest.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex04Hamming.hs`.
