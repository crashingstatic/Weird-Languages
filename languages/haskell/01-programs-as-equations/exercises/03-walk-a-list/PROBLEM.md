# Exercise 03: Walk a List

## What you're learning

Haskell has no loops. A list has two possible shapes, so a function over a list has two
equations:

- `[]` is the empty list.
- `x : xs` is a first item `x`, followed by the rest of the list, `xs`.

Instead of asking "what do I do next?", ask "if I already had the answer for `xs`, what
would the answer for `x : xs` be?"

## The problem

`countWhere test list` counts the items for which `test` gives `True`. The empty case is
done. Fill in the two blanks for a list with at least one item.

## The interface

```haskell
countWhere :: (a -> Bool) -> [a] -> Int   -- countWhere even [1, 2, 4] is 2
```

The lower-case `a` is a type variable, like `T` in a generic. `countWhere` works on a
list of anything, as long as the test accepts the same thing.

A `String` is a list of characters, so it works on text too.

## Hints

- Both blanks need the count for the rest of the list, `xs`.
- A call that passes the whole list again never ends. The test stops it after 10 seconds.
- Don't worry about recursion depth. One of the tests goes 100,000 calls deep.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex03WalkAList.hs`.
