# Exercise 02: Shapes

## What you're learning

A constructor can carry data, and each one can carry something different:

```haskell
data Shape
  = Circle Double
  | Rectangle Double Double
  | Triangle Double Double Double
```

In C this would be a struct with a tag and a union, and nothing would stop you reading the
radius of a rectangle. Here, the only way to reach the data is a pattern that names the
constructor, so you always know which shape you have.

## The problem

Fill in three blanks:

- the area of a rectangle;
- `s` in the area of a triangle, which is half the distance around it;
- a rectangle scaled by a factor. Every length is multiplied, so both sides change.

You take a shape apart with a pattern on the left, and put one together by using the
constructor as a function on the right.

## The interface

```haskell
area  :: Shape -> Double            -- area (Rectangle 3 4)    is 12.0
scale :: Double -> Shape -> Shape   -- scale 2 (Rectangle 3 4) is Rectangle 6.0 8.0
```

## Hints

- `/` divides `Double`s. `div` is only for whole numbers.
- `Rectangle factor * w` means `(Rectangle factor) * w`. Use parentheses around each
  argument that isn't a single name or number.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex02Shapes.hs`.
