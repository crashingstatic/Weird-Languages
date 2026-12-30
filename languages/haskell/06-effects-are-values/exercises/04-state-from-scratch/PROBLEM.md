# Exercise 04: State from Scratch

## What you're learning

Giving each leaf of a tree a number is easy with a counter that you can change. Without
one, every call must take the next number and give back the new one, and you must connect
them by hand:

```haskell
number (Fork left right) n =
  let (left', n1) = number left n
      (right', n2) = number right n1     -- write n here, and you have a bug
   in (Fork left' right', n2)
```

Passing the state along is what repeats here. "And then" can do it.

A step with a state is a function: from the state before, to a result and the state after.
Put that function in a type, write `>>=` for it, and `do` works. You've added mutable
variables to a language that has none, in about ten lines.

## The problem

1. Write `pure` and `>>=`. `State step >>= next` does the first step, gives its result to
   `next`, and does the step that comes out, with the state that the first one left.
2. Write `get` and `put`.
3. Write `numbered`, which gives each leaf a number from left to right. The state is the
   next number to use. Don't mention the state in the case for `Fork`.

Haskell wants a `Monad` to be a `Functor` and an `Applicative` too. `liftM` and `ap` write
those for you, and you can copy these lines for every monad you make.

## The interface

```haskell
newtype State s a = State {runState :: s -> (a, s)}

get      :: State s s
put      :: s -> State s ()
numbered :: Tree a -> State Int (Tree (Int, a))
```

`runState` takes the function out, so `runState step 5` runs a step with 5 as the state.

## Hints

- All of `pure`, `>>=`, `get` and `put` are `State (\before -> ...)`.
- For `>>=`: run `step` on the state before. You get an `a` and a new state. `next a` is
  another `State`, and `runState` lets you run it.
- If you write `numbered` for `Fork` with `do`, it has three lines.
- Haskell comes with this type, in `Control.Monad.State`.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex04StateFromScratch.hs`.
