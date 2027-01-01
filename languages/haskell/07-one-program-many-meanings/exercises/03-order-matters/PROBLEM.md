# Exercise 03: Order Matters

## What you're learning

There are two ways to combine a state with failure:

| Type | Is really | After a failure |
|---|---|---|
| `StateT s (Either e)` | `s -> Either e (a, s)` | the state is gone |
| `ExceptT e (State s)` | `s -> (Either e a, s)` | the state is still there |

If you catch a failure in the first one, you go on with the state from *before* the step, so
its changes are undone. In the second, they're kept.

Neither is better, and the choice can be a security bug. In Clojure, you chose with the kind
of reference. If something throws inside a `dosync`, its refs are as they were before. An
atom keeps what `swap!` did to it. Here you choose with the order of two types.

## The problem

`login` counts the attempt and then checks the password. `transfer` adds money to one account
and then checks whether the other one has enough. Both are written once, for *any* `m` that
has a state (`MonadState`) and can fail (`MonadError`). Whoever runs them picks the order.

1. Fill in `undoing` and `keeping`, which run a program in each of the two ways.
2. `logins` and `transfers` are written already, and each has a serious bug. Before you fix
   them, work out what an attacker could do with the first, and what the second does to
   your bank.

## The interface

```haskell
undoing   :: StateT s (Either String) a -> s -> (Either String a, s)
keeping   :: ExceptT String (State s) a -> s -> (Either String a, s)
logins    :: [String] -> [Either String ()]
transfers :: [Int] -> (Int, Int) -> (Int, Int)
```

## Hints

- `runExceptT` turns an `ExceptT e (State s) a` into a `State s (Either e a)`.
- An attacker sends a thousand wrong passwords. What does the counter say after each one?
- Each of the two needs a change of one word.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex03OrderMatters.hs`.
