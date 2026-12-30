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

## The problem

The starter lets you add meters to feet, because its types are too loose.

1. Replace the type variables, so that only sensible code compiles:
   - `meters` gives meters, and `feet` gives feet.
   - `add` works for any unit, if both lengths have the same one.
   - `toMeters` takes feet, and `toFeet` takes meters.
2. Fill in the two blanks.

Some of the tests hand a line of code to GHC, and check that it's accepted or rejected.

## The interface

```haskell
meters, feet     :: Double -> Length ...
add              :: Length ... -> Length ... -> Length ...
toMeters, toFeet :: Length ... -> Length ...
```

## Hints

- When should two type variables have the same name? When they must be the same type.
- `add :: Length a -> Length b -> Length a` compiles too. What does it allow?

## Run the tests

From `languages/haskell/`:

```bash
./check 08/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex01Units.hs`.
