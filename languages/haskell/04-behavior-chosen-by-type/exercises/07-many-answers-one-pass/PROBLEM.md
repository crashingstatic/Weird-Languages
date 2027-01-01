# Exercise 07: Many Answers, One Pass

## What you're learning

Suppose you want the count, the total and the range of a million numbers. Three passes are
wasteful. One loop that does all three is fast, but you can't reuse its parts, and splitting
the work between two machines takes new code.

Monoids give you both. If each part can be combined, then so can a record of the parts.

## The problem

`Stats` holds a count, a total and a `Spread`. `Sum Int` is a number that combines by
adding.

1. Say how to combine two `Stats`, and which `Stats` changes nothing.
2. Write `one`, the stats of a single number.
3. Write `statsOf`, which works on anything `Foldable`, including your tree.
4. Write `average`. There isn't one for an empty list.

In Clojure, `running-stats` (02/10) kept a `:mean` next to its `:count` and `:sum`. `Stats`
has no field for the average. Why not?

## The interface

```haskell
(<>)    :: Stats -> Stats -> Stats
mempty  :: Stats
one     :: Int -> Stats
statsOf :: Foldable t => t Int -> Stats
average :: Stats -> Maybe Double
```

## Hints

- `getSum` unwraps a `Sum`, and `Sum 1` wraps a number.
- `fromIntegral` turns an `Int` into a `Double`.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex07ManyAnswersOnePass.hs`.
