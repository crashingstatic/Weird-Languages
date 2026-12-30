# Exercise 08: Run-Length Encoding

## What you're learning

The scaffolding is gone: you write the signatures and choose the helpers. You'll also
meet a specification that isn't an example. "Decoding undoes encoding, for every list" is
a law, and aspect 05 will teach the computer to check laws like it.

## The problem

Run-length encoding replaces repeated items with a count.

- `encode "aaabcc"` is `[(3, 'a'), (1, 'b'), (2, 'c')]`.
- `decode` turns that back into `"aaabcc"`.

Two things must always hold:

- `decode (encode list)` is `list`, for every list.
- Runs are as long as possible, so two neighboring runs never hold the same item. Runs
  that are apart stay apart: `encode "aba"` has three runs.

You don't need to decide what `decode` does with a negative count.

## The interface

```haskell
encode :: Eq a => [a] -> [(Int, a)]
decode :: [(Int, a)] -> [a]
```

`Eq a =>` is a condition on `a`: this works for any type whose values can be compared
with `==` and `/=` ("not equal"). Without it, GHC would reject `==`, for the reason you saw in exercise 07.
Notice that `decode` doesn't need it.

`replicate 3 'x'` is `"xxx"`. To find functions like that, search
[Hoogle](https://hoogle.haskell.org) by type. Try `Int -> a -> [a]`.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex08RunLength.hs`.
