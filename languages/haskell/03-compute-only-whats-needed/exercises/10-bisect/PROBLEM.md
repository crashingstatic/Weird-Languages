# Exercise 10: Bisect

## What you're learning

Binary search finds one number in an ordered list. This is a more powerful cousin. The test
may be about anything, and it's allowed to say "I can't tell". All it needs is an honest
answer about a whole range at once.

This becomes the solver in the capstone. There, the test asks whether an input in some range
could make the program crash.

## The problem

A test looks at an interval and gives a `Verdict`:

| Verdict | Meaning |
|---------|---------|
| `Always` | every number in the interval passes |
| `Never` | no number in it passes |
| `Unsure` | it can't tell |

For example, "is `x * x` equal to 1,522,756?" for `x` from 0 to 2 billion is `Unsure`. For
`x` from 0 to 1,000 it's `Never`, because even 1,000 squared is too small. One answer rules
out a thousand numbers.

- `halves interval` splits an interval that holds at least two numbers. If the count is odd,
  the left half gets the extra number.
- `bisect test interval` gives the smallest number that passes, if there is one. When the
  test is unsure, look at each half. If it's unsure about a single number, that number
  doesn't count.

You already have the parts: `unfoldTree` describes the search, `dfs` goes through it, and
`safeHead` from exercise 01/09 takes the first answer.

Take care with `halves`. The well-known way to find the middle, `(lo + hi) / 2`, overflows
when both numbers are large. That bug sat in Java's own binary search for nine years. Here
the ends of an interval won't be negative, so you can avoid it.

## The interface

```haskell
halves :: Interval -> (Interval, Interval)
bisect :: (Interval -> Verdict) -> Interval -> Maybe Int
```

## Run the tests

From `languages/haskell/`:

```bash
./check 03/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex10Bisect.hs`.
