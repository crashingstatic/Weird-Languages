# Exercise 07: Many Answers, One Pass

## What you're learning

Suppose you want the count, the total and the range of a million numbers. Three passes are
wasteful. One loop that does all three is fast, but you can't reuse its parts, and splitting
the work between two machines takes new code.

Monoids give you both. If each part can be combined, then so can a record of the parts. That
takes no cleverness, because each field uses its own instance.

## The problem

`Stats` holds a count, a total and a `Spread`. `Sum Int` is a number that combines by
adding.

1. Say how to combine two `Stats`, and which `Stats` changes nothing.
2. Write `one`, the stats of a single number.
3. Write `statsOf`, which works on anything `Foldable`, including your tree.
4. Write `average`. There isn't one for an empty list.

`average` is worked out at the end and isn't a field. What would go wrong if you combined
averages? Compare the average of `[1]` and `[4, 4, 4]` with the average of all four numbers.

## The interface

```haskell
(<>)    :: Stats -> Stats -> Stats
mempty  :: Stats
one     :: Int -> Stats
statsOf :: Foldable t => t Int -> Stats
average :: Stats -> Maybe Double
```

## Hints

- You can write an operator's equation with the operator in the middle:
  `Stats c t s <> Stats c' t' s' = ...`.
- `getSum` unwraps a `Sum`, and `Sum 1` wraps a number.
- `fromIntegral` turns an `Int` into a `Double`.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex07ManyAnswersOnePass.hs`.
