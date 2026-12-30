# Exercise 03: Laws About Combining

## What you're learning

Every `Monoid` promises two things. GHC can't check either of them, and `mconcat`,
`foldMap` and your own code rely on both.

- **Associative:** it doesn't matter which two you combine first. That's what allows two
  machines to do half of the work each.
- **Identity:** combining with `mempty` changes nothing, on either side.

To test a law about your own type, QuickCheck needs to know how to make random values of
it. That's what the class `Arbitrary` is for. The starter has an instance that turns random
numbers, which QuickCheck can already make, into a random `Spread`.

## The problem

Fill in the two laws, and a third one:

- **Commutative:** the order doesn't matter. A `Monoid` need not obey this. Lists don't.

`<>` for `Spread` obeys all three. The last two tests are about an operation that keeps the
first low end and the last high end. The two Monoid laws can't see that it's wrong, because
it's a perfectly good Monoid. It just isn't the one you wanted.

## The interface

```haskell
associative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Spread -> Bool
identity    :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
commutative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
```

## Hints

- `op` is a function here, so you write `op a b` for `a <> b`.
- In `identity`, the first blank is about `nothing` on the left, and the second is about
  `nothing` on the right.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex03CombiningLaws.hs`.
