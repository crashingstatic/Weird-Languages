# Exercise 02: And Then

## What you're learning

In exercise 01/09, each step of `fullBoxes` could fail, and the code became a staircase:

```haskell
case firstMatch ... catalog of
  Nothing -> Nothing
  Just (_, sizes) -> case safeHead sizes of
    Nothing -> Nothing
    Just size -> safeDiv count size
```

Every step says `Nothing -> Nothing`. When code repeats, you give the repeated part a name.
This one is called "and then": if there's a value, go on with it.

## The problem

Write "and then" for three types, and use the first one to flatten `fullBoxes`.

- `Maybe`: go on if there's a value.
- `Either`: go on, or keep the problem that we already have.
- A list: go on with *every* item, and join the results.

When you're done, look at the three types next to each other:

```haskell
andThenMaybe  :: Maybe a    -> (a -> Maybe b)    -> Maybe b
andThenEither :: Either e a -> (a -> Either e b) -> Either e b
andThenList   :: [a]        -> (a -> [b])        -> [b]
```

They're the same type, except for what's around the `a`. The next exercise says what it's
called.

## The interface

```haskell
-- the three above, and

fullBoxes :: [(String, [Int])] -> String -> Int -> Maybe Int
```

## Hints

- In each case, `next` is a function that needs the `a`.
- For lists, a function you know already does this, with its arguments the other way round.
- A lambda after an operator needs no parentheses, and it reaches as far to the right as it
  can: ``Just 8 `andThenMaybe` \n -> Just (n + 1)``.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex02AndThen.hs`.
