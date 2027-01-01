# Exercise 01: Traffic Light

## What you're learning

`data` makes a new type by listing its values:

```haskell
data Light = Red | Yellow | Green
```

`Red`, `Yellow` and `Green` are called **constructors**. In Clojure these would be keywords,
and `:gren` is a keyword too. In C they'd be an enum, and `(enum light)7` compiles. A
`Light` is one of these three things, so a function with three equations is complete.

You'll also see `deriving (Eq, Show)`. It asks GHC to write `==` and `show` for the type.
Without it, you couldn't compare or print a `Light`.

## The problem

Fill in the two blanks. `previous` gives the light that comes *before* this one. Write it
with `next`, and without listing any cases.

Look at the hole fits that GHC lists for `next Yellow = _`. It finds all three
constructors, because the type has no other values.

Then try something. Delete the line `canGo Red = False` and run the test again. GHC warns you
before any test runs:

```
Pattern match(es) are non-exhaustive
In an equation for `canGo': Patterns of type `Light' not matched: Red
```

Put the line back when you've seen it.

## The interface

```haskell
data Light = Red | Yellow | Green

next     :: Light -> Light   -- next Red is Green
previous :: Light -> Light   -- previous Green is Red
canGo    :: Light -> Bool    -- canGo Red is False
```

## Hints

- Constructors start with a capital letter. Functions and variables never do.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex01TrafficLight.hs`.
