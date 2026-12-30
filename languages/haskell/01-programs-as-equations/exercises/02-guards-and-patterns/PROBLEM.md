# Exercise 02: Guards and Patterns

## What you're learning

Most functions have more than one case. Haskell gives you two ways to write them, and
both are still equations.

- **Guards** choose by condition. Each `|` is followed by a condition and a result.
- **Patterns** choose by shape. You write the equation several times, with different
  arguments on the left.

Both are tried from top to bottom, and the first match is used.

## The problem

`clamp low high x` moves `x` into the range from `low` to `high`, including both ends.
Its middle guard is missing.

`fizzBuzz n` gives `"Fizz"` for multiples of 3, `"Buzz"` for multiples of 5,
`"FizzBuzz"` for multiples of both, and the number itself (as text) for everything else.
Two of its four cases are missing.

`_` has two meanings, and this exercise uses both:

- On the **left** of `=`, it's a pattern that matches anything.
- On the **right**, it's a blank.

## The interface

```haskell
clamp    :: Int -> Int -> Int -> Int   -- clamp 0 10 42 is 10
fizzBuzz :: Int -> String              -- fizzBuzz 9    is "Fizz"
```

## Hints

- The blank in a guard has type `Bool`. GHC will tell you so.
- `otherwise` isn't a keyword. It's a name for `True`, which is why it goes last.
- `show 7` is `"7"`.
- Names from the top line, such as `n`, can be used anywhere under `where`.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex02GuardsAndPatterns.hs`.
