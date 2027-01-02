# Exercise 05: Check Any Monoid

## What you're learning

In exercise 03, you wrote laws for one type. But the Monoid laws are the same for every
Monoid, so you can write them once:

```haskell
brokenLaws :: (Eq a, Monoid a) => a -> a -> a -> [String]
```

A class comes with laws, and laws can be tested by a function that works for the whole
class. In Java terms: a test suite for an interface, which anyone who implements it can run.

## The problem

Write `brokenLaws`. It tries three laws on three values, and gives the names of the ones
that they break:

- `"associative"`, with all three values
- `"left identity"`: `mempty` on the left of the first value changes nothing
- `"right identity"`: `mempty` on the right of it changes nothing

The tests run it on five correct Monoids and on some broken ones.

**Then use it.** `Sum Double` looks like a Monoid too, but it breaks one of these laws. Find
three numbers that prove it, and store them in `proof`. You don't have to guess. `quickCheck`
can look for them:

```
$ ./check --ghci 05/05
ghci> import Test.QuickCheck
ghci> import Data.Monoid
ghci> quickCheck (\a b c -> ... Sum (c :: Double) ...)
```

What does your proof mean for a million numbers that are added on eight cores?

## The interface

```haskell
brokenLaws :: (Eq a, Monoid a) => a -> a -> a -> [String]
proof      :: (Double, Double, Double)
```

An empty list means that no law was broken.

## Hints

- `mempty` doesn't need a type. Comparing `mempty <> a` with `a` tells GHC which one you
  mean.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex05CheckAnyMonoid.hs`.
