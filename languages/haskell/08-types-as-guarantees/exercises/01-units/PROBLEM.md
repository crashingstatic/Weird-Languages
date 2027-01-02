# Exercise 01: Units

## What you're learning

In 1999, NASA lost the Mars Climate Orbiter. One program wrote numbers in pound-force
seconds, and another read them as newton-seconds. Both were just numbers, so nothing
complained.

You can put the unit into the type:

```haskell
newtype Length unit = Length Double
```

Look at the right side. `unit` isn't there. At run time, a `Length Meters` and a
`Length Feet` are both a plain number, and the unit costs nothing. But for the compiler
they're different types. A type variable like this one, which appears on the left and not on
the right, is called a **phantom type**.

In exercise 05/09 of the Clojure module, you put a tag on each number, and `apply-generic`
read it while the program ran. This tag exists only for the compiler.

## The problem

The starter lets you add meters to feet, because its types are too loose.

1. Replace the type variables, so that GHC accepts the first three lines and rejects the
   other four:

   ```haskell
   add (feet 1) (feet 2)
   toMeters (toFeet (meters 1))
   add (meters 5) (toMeters (feet 1000))

   add (meters 1) (feet 2)
   toMeters (toMeters (feet 1))
   toFeet (toFeet (meters 1))
   toFeet (add (feet 1) (feet 2))
   ```

2. Fill in the two blanks.

Some of the tests hand a line of code to GHC, and check that it's accepted or rejected.

## The interface

```haskell
meters, feet     :: Double -> Length ...
add              :: Length ... -> Length ... -> Length ...
toMeters, toFeet :: Length ... -> Length ...
```

## Hints

- `add :: Length a -> Length b -> Length a` compiles too. What does it allow?

## Run the tests

From `languages/haskell/`:

```bash
./check 08/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex01Units.hs`.
