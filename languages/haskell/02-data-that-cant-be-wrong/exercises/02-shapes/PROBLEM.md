# Exercise 02: Shapes

## What you're learning

A constructor can carry data, and each one can carry something different:

```haskell
data Shape
  = Circle Double
  | Rectangle Double Double
  | Triangle Double Double Double
  | Group [Shape]
```

In C this would be a struct with a tag and a union, and nothing would stop you reading the
radius of a rectangle. Here, the only way to reach the data is a pattern that names the
constructor, so you always know which shape you have.

## The problem

`area` and `scale` are done for the three simple shapes. In Clojure (05/04),
`make-composite` made one shape out of many: a one-off object with its own `area`. Here
it's one more constructor, `Group`.

Fill in the two blanks. A group's area is the area of everything in it, and scaling a
group scales everything in it. A group can hold other groups.

You take a shape apart with a pattern on the left, and put one together by using the
constructor as a function on the right.

## The interface

```haskell
area  :: Shape -> Double
scale :: Double -> Shape -> Shape

-- area (Group [Rectangle 3 4, Rectangle 1 1]) is 13.0
-- scale 2 (Rectangle 3 4)                     is Rectangle 6.0 8.0
```

## Run the tests

From `languages/haskell/`:

```bash
./check 02/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex02Shapes.hs`.
