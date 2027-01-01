# Exercise 06: Map the Tree

## What you're learning

`map` works on lists. Its general form is `fmap`, which works on anything that is a
`Functor`:

```haskell
fmap :: Functor f => (a -> b) -> f a -> f b
```

Here `f` isn't a type but something that *makes* one: a list of, a `Maybe`, a `Tree`. So one
function works with every kind of container, and gives back the same kind. Clojure's `map`
takes any collection too, but always gives back a sequence. Map over a set, and the set is
gone.

A `Functor` makes a promise that GHC can't check: `fmap` changes the values and nothing
else. The shape stays as it was.

## The problem

1. Write the `Functor` instance for the tree of choices.
2. Write `showAll`, which shows every value inside any `Functor`.
3. The search tree from exercise 02/07 is a tree as well. Try, on paper, to write the
   obvious `fmap` for it, and then `fmap negate` a tree that holds 1, 2 and 3. Is the result
   still a valid search tree?

   Then write `mapSearchTree`, which does it correctly. Look at its type. Which part shows
   that it can't be `fmap`?

## The interface

```haskell
fmap          :: (a -> b) -> Tree a -> Tree b
showAll       :: (Functor f, Show a) => f a -> f String
mapSearchTree :: Ord b => (a -> b) -> SearchTree a -> SearchTree b
```

## Hints

- You'll often see `fmap f x` written as `f <$> x`. It's the same function.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex06MapTheTree.hs`.
