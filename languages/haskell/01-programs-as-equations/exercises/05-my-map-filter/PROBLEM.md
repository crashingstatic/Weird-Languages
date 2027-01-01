# Exercise 05: Your Own map and filter

## What you're learning

You wrote `my-map` and `my-filter` in Clojure (02/04 and 02/05). Here they're equations,
with no `if`, no `first` and no `rest`. Then you'll write a third function, which Clojure
has no need for.

## The problem

Write three functions. All of them keep the original order.

- `myMap f list` applies `f` to every item.
- `myFilter test list` keeps the items for which `test` is `True`.
- `myZipWith f xs ys` walks two lists together and combines each pair of items with `f`.
  It stops at the end of the shorter list. Two equations are enough.

Clojure's `map` does the last one as well: `(map + [1 2] [10 20])` is `(11 22)`. Haskell's
`map` can't. Its type says that there's one list.

## The interface

```haskell
myMap     :: (a -> b) -> [a] -> [b]
myFilter  :: (a -> Bool) -> [a] -> [a]
myZipWith :: (a -> b -> c) -> [a] -> [b] -> [c]

-- myMap (* 10) [1, 2]            is [10, 20]
-- myFilter even [1, 2]           is [2]
-- myZipWith (+) [1, 2] [10, 20]  is [11, 22]
```

`myMap` has two type variables, because the result can hold a different type:
`myMap even [1, 2]` is `[False, True]`.

## Constraints

- Don't use `map`, `filter`, `zip`, `zipWith` or a list comprehension.

## Hints

- Replace `myMap = _` with as many equations as you need.
- Calling a function binds tighter than `:`, or any other operator.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex05MyMapFilter.hs`.
