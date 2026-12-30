# Exercise 03: Do Notation

## What you're learning

Your three "and then" functions are one function. Haskell writes it `>>=`, and calls it
"bind". It belongs to a class:

```haskell
class Applicative m => Monad m where
  (>>=) :: m a -> (a -> m b) -> m b
```

So a **monad** is a type with a way to say "and then". There's also `pure`, which wraps a
plain value: `Just`, `Right`, or a list with one item. That's all the word means here.

Because so much code is a chain of steps, there's a notation for it:

```haskell
do x <- first          first >>= \x ->
   y <- second x         second x >>= \y ->
   pure (x + y)            pure (x + y)
```

Both sides mean the same, and GHC turns the left into the right. `x <- first` isn't an
assignment. It names the value that the rest of the block goes on with. If `first` is
`Nothing` or a `Left`, there is no rest.

A line without an arrow, such as `putStrLn "hi"`, ignores the value.

## The problem

Fill in the blanks in the evaluator of your language: once with `do`, and once with `>>=`,
so that you've seen what `do` stands for.

Compare `evaluate` with what you wrote in 02/08. The checks for `Left` are gone, and it still
stops at the first fault.

## The interface

```haskell
evaluate :: Store Int -> Expr -> Either Fault Int
decide   :: Store Int -> Cond -> Either Fault Bool
```

## Hints

- The right side of an arrow must be an `Either Fault` something. After the arrow, the name
  on its left is a plain `Int`.
- `arith op` and `rel op`, from 02/08, work on plain numbers.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex03DoNotation.hs`.
