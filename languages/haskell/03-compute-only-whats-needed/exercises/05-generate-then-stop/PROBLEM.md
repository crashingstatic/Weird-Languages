# Exercise 05: Generate, Then Stop

## What you're learning

Think of a loop that improves a guess until it's good enough. It mixes two decisions: how
to get the next guess, and when to stop. To reuse one without the other, you'd have to pull
the loop apart.

With endless lists they were never together. One function makes *all* the guesses. Another
picks the first one that's good enough. Neither knows about the other.

## The problem

Write the stopping half once:

- `within tolerance items` gives the first item that differs from the one before it by at
  most `tolerance`. If the list ends before that, it gives the last item.

Then use it for two unrelated problems.

**Square roots.** If `guess` is close to the square root of `n`, then the average of
`guess` and `n / guess` is closer.

- `guesses n` starts from 1 and improves forever.
- `squareRoot tolerance n` is the first one that's good enough.

**Slopes.** The slope of `f` at `x` is close to `(f (x + h) - f x) / h`, and gets closer as
`h` shrinks.

- `slopes f x` uses `h = 1`, then `1/2`, then `1/4`, and so on forever.
- `slopeAt tolerance f x` is the first one that's good enough.

You shouldn't need to change `within` for the second problem. That's the point. SICP does
the same in section 3.5.3.

## The interface

```haskell
within     :: Double -> [Double] -> Double
guesses    :: Double -> [Double]
squareRoot :: Double -> Double -> Double
slopes     :: (Double -> Double) -> Double -> [Double]
slopeAt    :: Double -> (Double -> Double) -> Double -> Double
```

## Hints

- `iterate` does most of the work for both endless lists.
- `(a : b : rest)` matches a list with at least two items. When you call `within` again,
  don't drop `b`, because the next pair needs it.
- `last` gives the last item of a list.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex05GenerateThenStop.hs`.
