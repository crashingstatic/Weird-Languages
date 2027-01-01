# Exercise 01: First Equations

## What you're learning

A Haskell function is an equation. `square x = x * x` says that the two sides are equal,
always and everywhere. There is no `return` and there are no statements.

So you can work out a result on paper by swapping a call for its right-hand side:

```haskell
square (2 + 1)
= (2 + 1) * (2 + 1)
= 9
```

In Clojure you could do this too, until a function touched an atom: two calls of
`(swap! counter inc)` give two different results. Here you can always do it.

You'll also learn to read what GHC says about a blank. You'll do that in every aspect.

## The problem

Two functions about rectangles have blanks, written `_`. `perimeter` has to be a single
call of `area`. Which rectangle has an area that's as large as the distance around this
one?

**Run the test before you change anything.** For the first blank, GHC says
(shortened here):

```
* Found hole: _ :: Int
* Relevant bindings include
    height :: Int
    width :: Int
  Valid hole fits include
    width :: Int
    height :: Int
    maxBound :: forall a. Bounded a => a
```

- **Found hole** gives the type the blank must have. Here it's `Int`.
- **Relevant bindings** lists the names you can use, with their types.
- **Valid hole fits** lists values that GHC found with the right type. The right type
  isn't always the right answer: `width` fits this blank, and it's wrong.

Now fill in the blanks.

## The interface

```haskell
area      :: Int -> Int -> Int   -- area 3 4      is 12
perimeter :: Int -> Int -> Int   -- perimeter 3 4 is 14
```

Read `::` as "has type". The last type is the result, and the ones before it are the
arguments.

## Hints

- You call a function by writing its arguments after it, with spaces: `area 3 4`. In
  Clojure, parentheses go around the call. Here they only group, so an argument needs them
  if it's more than one name or number.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex01FirstEquations.hs`.
