# Exercise 07: Machine

## What you're learning

In 04/09, you wrote one evaluator that works on numbers and on ranges. But it only did
expressions. Statements also read variables, write them, make decisions and crash, and
`run` from 02/09 has one fixed way to do each.

The class `Machine` lists those as capabilities:

| Function | A normal run | Something else |
|---|---|---|
| `getVar`, `setVar` | look in a store | hold formulas, count uses |
| `branch` | compare two numbers | record it, or go *both* ways |
| `crash` | stop with a fault | record it, and go on |

If you write the interpreter against this class, it can do all of these. In the next three
exercises you'll write three machines for it. The capstone is a fourth, and it doesn't
change the interpreter at all.

## The problem

Write `evaluate` and `exec`. They only know that `m` is a `Machine`.

- `evaluate` uses `number` and `combine` from 04/09, and `getVar`.
- `exec` runs statements in order. Every condition, including the one in an `Assert`,
  evaluates its left side and then its right side, and then asks `branch`.
- If an `Assert` turns out false, call `crash`. What happens next is up to the machine. If
  `crash` comes back, go on with the next statement.

`Value m` is an **associated type**: each machine says what its values are, next to its
functions. For an ordinary machine it's `Int`.

## The interface

```haskell
class (Monad m, Domain (Value m)) => Machine m where
  type Value m :: Type
  getVar :: Name -> m (Value m)
  setVar :: Name -> Value m -> m ()
  branch :: Cond -> Value m -> Value m -> m Bool
  crash  :: Cond -> m ()

evaluate :: Machine m => Expr -> m (Value m)
exec     :: Machine m => [Stmt] -> m ()
```

## Hints

- `do` works in any `Machine`, because every `Machine` is a `Monad`.
- `mapM_ step statements` does `step` for each statement in order. `when` and `unless` do
  something only if a `Bool` is true, or false.
- A `While` that's true runs its block, and then the same `While` again.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex07Machine.hs`.
