# Exercise 04: Partial Application

## What you're learning

Every Haskell function takes one argument. `Int -> Int -> Int -> Bool` really means
`Int -> (Int -> (Int -> Bool))`: give it one `Int` and you get back a function that wants
the rest.

So you can stop partway. `between 18 65` is a finished value: a function from `Int` to
`Bool`. In Clojure that took `partial`, and a call with too few arguments was an error.
Here it's a function. If you forget an argument, GHC complains later, where you use the
result.

`.` is `comp`: `(f . g) x = f (g x)`.

## The problem

Write five functions:

- `between low high n` is `True` when `n` is in the range, including both ends.
- `applyTwice f x` applies `f` to `x`, then applies `f` to the result.
- `sixteenTimes f x` applies `f` sixteen times. Write it with the name `applyTwice` three
  times, and nothing else: no arguments, no numbers, no `.`. Why isn't it eight? (SICP,
  exercise 1.41.)
- `workingAge ages` counts the ages from 18 to 65, including both. Use `between`.
- `slug title` turns a title into the last part of a web address. The result has only
  lower-case letters, digits and `-`. Each `-` stands for a space in the title, and
  everything else is gone, even a `-` that was already there.

## The interface

```haskell
between      :: Int -> Int -> Int -> Bool
applyTwice   :: (a -> a) -> a -> a
sixteenTimes :: (a -> a) -> a -> a
workingAge   :: [Int] -> Int
slug         :: String -> String   -- slug "What's new?" is "whats-new"
```

## Hints

- `map` and `filter` take their arguments in the same order as in Clojure.
- `toLower` and `isAlphaNum` are already imported. Ask GHC for a type with
  `ghci-9.10.3 -e ':type Data.Char.isAlphaNum'`.
- `if n < 0 then -n else n` is an expression, as in Clojure.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex04PartialApplication.hs`.
