# Exercise 03: Walk a List

## What you're learning

A list has two possible shapes, so a function over a list often has two equations:

- `[]` is the empty list.
- `x : xs` is a first item `x`, followed by the rest of the list, `xs`.

A pattern can look further ahead: `x : y : rest` is a list with at least two items.

## The problem

`countWhere test list` counts the items for which `test` gives `True`. It's finished, to
show you the notation.

`climbs list` counts the items that are larger than the item just before them. Its first
pattern takes *two* items off the list. Which lists are left for the second equation?

Clojure's `[x y & rest]` would fit any list, and give you `nil` for what isn't there. This
pattern doesn't fit a list that's too short.

## The interface

```haskell
countWhere :: (a -> Bool) -> [a] -> Int   -- countWhere even [1, 2, 4] is 2
climbs     :: [Int] -> Int                -- climbs [3, 1, 4, 5] is 2
```

The lower-case `a` is a type variable, like `T` in a generic. `countWhere` works on a
list of anything, as long as the test accepts the same thing.

A `String` is a list of characters, so it works on text too.

## Hints

- In Clojure, a plain recursion that's 100,000 calls deep runs out of stack, so you'd use
  `recur` and an accumulator. You don't need either here. One of the tests goes that deep.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex03WalkAList.hs`.
