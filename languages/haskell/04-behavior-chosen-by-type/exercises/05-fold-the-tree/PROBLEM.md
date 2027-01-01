# Exercise 05: Fold the Tree

## What you're learning

In Clojure you went through the same kind of tree three times, with `tree-sum`,
`count-occurrences` and `my-flatten` (03/07 to 03/09). Each one only combined the values
differently. `foldMap` is the walk, written once:

```haskell
foldMap :: Monoid m => (a -> m) -> Tree a -> m
```

It turns each value into something that can be combined, and combines the results. You write
how to visit the values. The `Monoid` that the caller picks decides what comes out.

A type with a `foldMap` can be `Foldable`, and then `length`, `sum`, `maximum`, `elem`,
`toList` and about ten more functions work on it. You don't write any of them.

## The problem

1. Write `foldMap` for the tree from exercise 03/09, from left to right.
2. Write `spreadOfTree` with `foldMap` and the `Spread` from exercise 02.
3. Write `anyAnswer` with `foldMap` and `Any`. `Any` is a `Bool` that combines with "or".

## The interface

```haskell
foldMap      :: Monoid m => (a -> m) -> Tree a -> m
spreadOfTree :: Tree Int -> Spread
anyAnswer    :: (a -> Bool) -> Tree a -> Bool
```

## Hints

- There's one equation for each constructor. What should a dead end give, if it must not
  change the result?
- `Any True` wraps a `Bool`, and `getAny` unwraps it.

## A note on where instances live

This instance is for a type from aspect 03, but it isn't in the same file as the type. GHC
calls that an **orphan instance**, and warns about it when you turn all warnings on. In a
real project, put an instance next to its type or its class. Otherwise, two libraries could
each define one, and nobody could use both. This course breaks the rule on purpose, so that
each exercise can add one thing.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex05FoldTheTree.hs`.
