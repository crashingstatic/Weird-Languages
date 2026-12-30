# Exercise 08: The Ordinary Machine

## What you're learning

Your `exec` can't run anything yet, because there's no machine. The first one gives programs
their normal meaning.

You already have an interpreter that does this, `run` from 02/09. That's useful: it's the
model to test against. If the two agree on hundreds of random programs, then the split into
`exec` and a machine hasn't changed what programs mean.

## The problem

1. Write the instance of `Machine` for a `StateT` with a store of numbers, on top of
   `Either Fault`.
   - Reading a variable that isn't there is the fault `Unbound`.
   - `branch` compares the two numbers. It gets the condition as it was written too, and
     here it only needs the operator.
   - `crash` stops with the fault `AssertFailed`.
2. Write `runOrdinary`, which runs statements from a store and gives the final store or the
   first fault.

The capstone uses this machine to prove that a crash it predicts really happens.

## The interface

```haskell
type Ordinary = StateT (Store Int) (Either Fault)

runOrdinary :: [Stmt] -> Store Int -> Either Fault (Store Int)
```

`gets f` reads the state and applies `f` to it. `modify f` changes the state with `f`.
`execStateT step state` runs a step and gives only the final state.

`exec` works for every machine, so GHC has to know which one you mean. Say it with a type:
`exec statements :: Ordinary ()`.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex08OrdinaryMachine.hs`.
