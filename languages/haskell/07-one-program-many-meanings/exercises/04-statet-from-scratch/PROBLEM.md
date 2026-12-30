# Exercise 04: StateT from Scratch

## What you're learning

A type such as `StateT` that adds one ability to another monad is called a **monad
transformer**. There isn't much to it. Compare your `State` from 06/04 with this:

```haskell
newtype State  s   a = State  {runState  :: s ->   (a, s)}
newtype StateT s m a = StateT {runStateT :: s -> m (a, s)}
```

Running a step used to give a pair. Now it gives a *step in `m`* that gives a pair. `m` can
be `Maybe`, `IO`, a list, or another `StateT`.

## The problem

Write `pure`, `>>=`, `get`, `put` and `lift`. You may only use what every monad has, because
you don't know which one `m` is.

The tests use your type on top of `Maybe`, `Either`, lists, `IO` and itself.

When you're done, look at `StateT String Maybe a`. It's a function from a text to
`Maybe (a, String)`. That's your `Parser`.

## The interface

```haskell
newtype StateT s m a = StateT {runStateT :: s -> m (a, s)}

get  :: Monad m => StateT s m s
put  :: Monad m => s -> StateT s m ()
lift :: Monad m => m a -> StateT s m a
```

## Hints

- Start from your solution to 06/04. Wherever it made a pair, you now need a step in `m`
  that gives the pair.
- In `>>=`, use `do` for `m` to run the first step and take its pair apart:
  `(a, between) <- step before`.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex04StateTFromScratch.hs`.
