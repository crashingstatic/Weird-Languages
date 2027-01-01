# Exercise 02: Guards and Patterns

## What you're learning

- **Guards** choose by condition, like `cond`. Each `|` is followed by a condition and a
  result.
- **Patterns** choose by shape. They look like Clojure's destructuring, but a pattern can
  also fail to fit, and then the next equation is tried.

Both are tried from top to bottom, and the first match is used. If none of an equation's
guards holds, the next equation is tried too.

## The problem

`clamp low high x` moves `x` into the range from `low` to `high`, including both ends. You
wrote it in Clojure (01/03), with the number first. Exercise 04 shows why it comes last
here. Both conditions are missing.

`fizzBuzz n` gives `"Fizz"` for multiples of 3, `"Buzz"` for multiples of 5,
`"FizzBuzz"` for multiples of both, and the number itself (as text) for everything else.
Its four answers are in the right order, but every pattern is `_`, so the first equation
always wins. Change some of the `_` to `0`, and nothing else. GHC warns about every
equation that can't be reached.

`_` has two meanings, and this exercise uses both:

- In the place of an **argument**, it's a pattern that matches anything.
- In the place of a **value** or a condition, it's a blank.

## The interface

```haskell
clamp    :: Int -> Int -> Int -> Int   -- clamp 0 10 42 is 10
fizzBuzz :: Int -> String              -- fizzBuzz 9    is "Fizz"
```

## Hints

- `otherwise` isn't a keyword. It's a name for `True`, which is why it goes last.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex02GuardsAndPatterns.hs`.
