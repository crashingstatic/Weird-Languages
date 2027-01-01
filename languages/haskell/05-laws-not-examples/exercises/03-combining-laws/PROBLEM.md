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

`<>` for `Spread` obeys all three. But obeying the laws doesn't make an operation the right
one. Show that: **write `sneaky`**, an operation that obeys `associative` and `identity` (with
`NoNumbers`), and still isn't `<>`.

## The interface

```haskell
associative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Spread -> Bool
identity    :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
commutative :: (Spread -> Spread -> Spread) -> Spread -> Spread -> Bool
sneaky      :: Spread -> Spread -> Spread
```

## Hints

- `op` is a function here, so you write `op a b` for `a <> b`.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex03CombiningLaws.hs`.
