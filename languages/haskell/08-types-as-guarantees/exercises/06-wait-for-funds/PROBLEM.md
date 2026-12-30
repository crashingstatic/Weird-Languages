# Exercise 06: Wait for Funds

## What you're learning

With locks, moving money between two accounts is a classic trap. Lock them in the wrong
order, and two transfers wait for each other forever. If a transfer should also *wait* for
money to arrive, you need a condition variable, and every deposit has to remember to signal
it.

**Software transactional memory** works like a database transaction, but on variables:

| Function | What it does |
|---|---|
| `readTVar`, `writeTVar`, `modifyTVar'` | read, set or change a shared variable |
| `retry` | give up for now, and start again when something we've read changes |
| `atomically` | run a transaction. Other threads see all of it or nothing |

A transaction has the type `STM a`. You can build a bigger one from smaller ones with `do`,
and it's still one transaction.

This is also about types. A transaction may run several times before it succeeds, so it
mustn't print anything or send an email. In other languages, that's a warning in the
documentation. Here, `STM` isn't `IO`, so it doesn't compile.

## The problem

Write four transactions:

- `deposit` adds money.
- `withdraw` takes money, and waits until there's enough.
- `transfer` moves money, and waits until there's enough. An account may pay itself. That
  changes nothing. In 2020, someone took about eight million dollars out of the lending
  platform bZx, because an account that paid itself ended up with more.
- `total` adds up some balances.

None of them calls `atomically`. That's for whoever runs them.

## The interface

```haskell
type Account = TVar Int

deposit  :: Account -> Int -> STM ()
withdraw :: Account -> Int -> STM ()
transfer :: Account -> Account -> Int -> STM ()
total    :: [Account] -> STM Int
```

## Hints

- `STM` is a monad, so `do`, `traverse` and the rest work as you'd expect.
- Write `transfer` with the other two. Then paying yourself just works.

## Try it yourself

```
$ ./check --ghci 08/06
ghci> import Control.Concurrent.STM
ghci> account <- newTVarIO 100 :: IO Account
ghci> atomically (withdraw account 30)
ghci> readTVarIO account
70
ghci> atomically (withdraw account 30 >> putStrLn "paid")
```

The last line doesn't compile.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex06WaitForFunds.hs`.
