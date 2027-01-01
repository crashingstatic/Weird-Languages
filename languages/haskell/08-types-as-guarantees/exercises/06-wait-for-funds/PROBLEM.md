# Exercise 06: Wait for Funds

## What you're learning

You've written this transfer before, with refs and `dosync` (exercise 06/06 of the Clojure
module). If there wasn't enough money, it returned `false`, and somebody had to try again
later. This one *waits* until the money is there.

You've built something that waits, too: the queue in Clojure's 06/08. The hard part was the
moment between looking and starting to wait. And everybody who added an item had to wake up
whoever was waiting. Here, a deposit knows nothing about the transfers that wait for it.

`TVar` is Haskell's `ref`, and `atomically` is its `dosync`:

| Function | What it does |
|---|---|
| `readTVar`, `writeTVar`, `modifyTVar'` | read, set or change a shared variable |
| `retry` | give up for now, and start again when something we've read changes |
| `atomically` | run a transaction. Other threads see all of it or nothing |

Be careful with the word "retry". A Clojure transaction starts again by itself if another one
got in its way. That happens here too. But `retry` is something that *you* call, when you
don't like what you've read.

A transaction has the type `STM a`. You can build a bigger one from smaller ones with `do`,
and it's still one transaction.

This is also about types. A transaction may run several times before it succeeds, so it
mustn't print anything or send an email. In Clojure, that's a warning in the documentation,
and a `println` in a `dosync` may print twice. Here, `STM` isn't `IO`, so it doesn't compile.

## The problem

Write five transactions:

- `deposit` adds money.
- `withdraw` takes money, and waits until there's enough.
- `transfer` moves money, and waits until there's enough. An account may pay itself. That
  changes nothing. In 2020, someone took about eight million dollars out of the lending
  platform bZx, because an account that paid itself ended up with more.
- `payAll` makes several payments from one account. Everybody gets their money, or nobody
  does yet. In Clojure, what would two calls of your `transfer` in one `dosync` do, if the
  second one returned `false`?
- `total` adds up some balances.

None of them calls `atomically`. That's for whoever runs them.

## The interface

```haskell
type Account = TVar Int

deposit  :: Account -> Int -> STM ()
withdraw :: Account -> Int -> STM ()
transfer :: Account -> Account -> Int -> STM ()
payAll   :: Account -> [(Account, Int)] -> STM ()
total    :: [Account] -> STM Int
```

## Hints

- `STM` is a monad, so `do`, `traverse` and the rest work as you'd expect.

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
