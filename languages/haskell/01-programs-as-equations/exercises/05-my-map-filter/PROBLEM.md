# Exercise 05: Your Own map and filter

## What you're learning

`map` and `filter` aren't built into the language. Each is a few lines of ordinary
Haskell, with the same two equations as `countWhere`. This time the answer is a list, so
you build it with `:` instead of adding with `+`.

## The problem

Write both from scratch:

- `myMap f list` applies `f` to every item.
- `myFilter test list` keeps the items for which `test` is `True`.

Both keep the original order.

Nothing is copied back or changed in place. `x : rest` makes a new list that starts with
`x` and shares `rest`.

## The interface

```haskell
myMap    :: (a -> b) -> [a] -> [b]      -- myMap (* 10) [1, 2]  is [10, 20]
myFilter :: (a -> Bool) -> [a] -> [a]   -- myFilter even [1, 2] is [2]
```

`myMap` has two type variables, because the result can hold a different type:
`myMap even [1, 2]` is `[False, True]`.

## Constraints

- Don't use `map`, `filter` or a list comprehension.

## Hints

- Replace `myMap = _` with two equations, one for `[]` and one for `(x : xs)`.
- `f x : myMap f xs` needs no parentheses. Calling a function binds tighter than `:`.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex05MyMapFilter.hs`.
