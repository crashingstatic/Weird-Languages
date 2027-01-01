# Exercise 01: Endless Lists

## What you're learning

Haskell doesn't compute a value until something needs it. This is called **laziness**, and
it means that a list can go on forever. You can name it, pass it around and transform it.
The program only stops being fine if someone asks for the end.

Clojure's `map` was lazy too, but only because somebody wrote it that way. Your own `my-map`
(02/04) probably wasn't. On `(range)`, it would never have given you a first element.

Your `myMap` from 01/05 does the same steps. Run `./check --ghci 01/05`, and ask for
`take 3 (myMap (+ 1) [0 ..])`. (`[0 ..]` is 0, 1, 2 and so on forever. If nothing happens,
press `Ctrl+C`.)

In Haskell this is how every value works.

## The problem

Fill in three blanks:

- `countFrom n` is `n`, then `n + 1`, and so on forever.
- `powersOfTwo` is `1, 2, 4, 8` and so on. `iterate f x` is the list
  `x, f x, f (f x), ...`.
- `squaresBelow limit` is every square below the limit. It starts from *all* the squares,
  and keeps the ones it needs.

## The interface

```haskell
countFrom    :: Int -> [Int]
powersOfTwo  :: [Integer]
squaresBelow :: Int -> [Int]   -- squaresBelow 50 is [0,1,4,9,16,25,36,49]
```

An `Integer` can be as large as you like. An `Int` has 64 bits.

## Hints

- For the last blank, GHC suggests more than one function with the right type. One of them
  never finishes. Why?
- To look at an endless list in GHCi, use `take`, as above. The module README shows more.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex01EndlessLists.hs`.
