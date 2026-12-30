# Exercise 05: Test without Mocks

## What you're learning

Code that asks for the time is hard to test. You can wait an hour, or use a library that
swaps the clock behind the program's back, or pass a `Clock` object through every
constructor.

Here you say what the code needs, as a class over monads:

```haskell
class Monad m => Host m where
  currentTime :: m Int
  record      :: String -> m ()

checkSession :: Host m => String -> Int -> m Bool
```

`checkSession` works on **any** `m` that can tell the time and log. `IO` can do both. So can
a type of your own, where the time is a list of numbers and the log is a list of lines.

The type tells you more than what the function needs. It also tells you that this is *all*
it can do. It can't open a file, because `Host` doesn't offer that.

## The problem

1. Write the code that you want to test: `checkSession` and `timed`.
2. Write the pretend host. `Fake` is a `State` that holds the times the clock will show and
   the lines logged so far.
3. Write `simulate`, which runs something on the pretend host.

A session is good for 3600 seconds, *including* the last one.

## The interface

```haskell
checkSession :: Host m => String -> Int -> m Bool
timed        :: Host m => String -> m a -> m a
simulate     :: [Int] -> Fake a -> (a, [String])
```

## Hints

- Write `checkSession` and `timed` with `do`, as if `m` were `IO`.
- `Fake` followed by a `State` action makes a `Fake` action. `Fake $ do ...` lets you write
  it as a block.
- The state is a pair, so `(times, logged) <- get` takes it apart.
- `deriving (Functor, Applicative, Monad)` on a `newtype` borrows the instances of the type
  inside.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex05TestWithoutMocks.hs`.
