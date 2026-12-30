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

The tests run it on five correct Monoids and on some broken ones. One of them may surprise
you. Adding numbers of type `Double` isn't associative, because each step rounds. If you add
a million of them on eight cores, the total can depend on how the work was split.

## The interface

```haskell
brokenLaws :: (Eq a, Monoid a) => a -> a -> a -> [String]
```

An empty list means that no law was broken.

## Hints

- Make a list of names and results, and keep the names of the ones that failed. A list
  comprehension can do that: `[name | (name, ok) <- laws, ...]`.
- `mempty` doesn't need a type. Comparing `mempty <> a` with `a` tells GHC which one you
  mean.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex05CheckAnyMonoid.hs`.
