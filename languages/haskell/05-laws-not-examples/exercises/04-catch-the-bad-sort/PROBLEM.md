# Exercise 04: Catch the Bad Sort

## What you're learning

A law is only as good as the bugs it catches. "The result is in order" sounds like a
complete description of sorting, but a function that always gives `[]` obeys it.

A useful habit: when you've written a law, try to write a *wrong* function that obeys it. If
you can, something is missing.

## The problem

Write `sortLaw`. It takes a sorting function and a list, and says whether the function
sorted that list correctly. Write it yourself, and don't compare with Haskell's own `sort`.
You often won't have a second version to compare with.

The tests try two correct sorts and eight broken ones.

## The interface

```haskell
sortLaw :: ([Int] -> [Int]) -> [Int] -> Bool
```

## Hints

- If a test says that your law accepts a broken version, work out by hand what that version
  gives for a short list.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex04CatchTheBadSort.hs`.
