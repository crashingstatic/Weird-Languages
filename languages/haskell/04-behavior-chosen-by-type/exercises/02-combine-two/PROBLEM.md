# Exercise 02: Combine Two

## What you're learning

Many things can be combined in pairs: numbers by adding, lists by joining, log files by
merging. Haskell has two classes for that.

- `Semigroup` has `<>`, which combines two values into one.
- `Monoid` adds `mempty`, a value that changes nothing when you combine it with another.

You know the idea from Clojure. `(+)` is 0 and `(*)` is 1, and that's what `reduce` gives
you for an empty list (02/06). In Haskell it's part of the type. In return, you get every
function that works on "things that can be combined", such as `mconcat`, which combines a
whole list.

## The problem

A `Spread` remembers the smallest and largest number seen so far. Fill in the blanks, so
that two spreads combine into the spread of all their numbers.

What would go wrong without `NoNumbers`?

## The interface

```haskell
(<>)     :: Spread -> Spread -> Spread   -- Spread 3 8 <> Spread 5 9 is Spread 3 9
mempty   :: Spread
spreadOf :: [Int] -> Spread
```

`low'` is an ordinary name. Haskell allows `'` in names, and it's read "low prime".

## Run the tests

From `languages/haskell/`:

```bash
./check 04/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex02CombineTwo.hs`.
