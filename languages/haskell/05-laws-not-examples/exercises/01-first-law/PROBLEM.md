# Exercise 01: Your First Law

## What you're learning

The tests you usually write are examples: "encoding `aab` gives this". You choose the
inputs, so you find the bugs you thought of.

A **law**, also called a property, says what must be true for *every* input:

```haskell
roundTrip xs = decode (encode xs) == xs
```

The QuickCheck library then makes up hundreds of inputs and looks for one that breaks the
law. If you've used a fuzzer, this is one that also knows what the right answer looks like.

It works well in Haskell because the functions are pure. An input that fails will always
fail again, and nothing has to be reset between runs.

## The problem

Fill in two laws about run-length encoding from exercise 01/08.

- `roundTrip`: decoding gives back what was encoded.
- `runsAreLongest`: two runs next to each other never hold the same item.

The encoder and decoder are **arguments** of each law. The tests use that to turn the
question around: they give your law a correct version, which it must accept, and broken
versions, which it must catch. Every exercise in this aspect is tested this way.

Two of the tests show what each law *can't* catch. That's why you need both.

## The interface

```haskell
roundTrip      :: ([Bool] -> [(Int, Bool)]) -> ([(Int, Bool)] -> [Bool]) -> [Bool] -> Bool
runsAreLongest :: ([Bool] -> [(Int, Bool)]) -> [Bool] -> Bool
```

## Try it yourself

This opens GHCi with the exercise and QuickCheck loaded:

```
$ ./check --ghci 05/01
ghci> import Test.QuickCheck
ghci> quickCheck myRoundTrip
+++ OK, passed 100 tests.
```

## Hints

- `zipWith f runs (drop 1 runs)` applies `f` to each run and the one after it. `and` says
  whether every result is `True`.
- The second blank is a function that takes two runs. It can be a lambda with patterns:
  `\(_, a) (_, b) -> ...`.
- The laws use `Bool` items because random lists of `Bool` are full of repeats. Random
  numbers would almost never repeat, and nothing would be grouped.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex01FirstLaw.hs`.
