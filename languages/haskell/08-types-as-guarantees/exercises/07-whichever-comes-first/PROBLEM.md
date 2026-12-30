# Exercise 07: Whichever Comes First

## What you're learning

`withdraw` waits until an account has enough money. Now you want to pay from checking or
from savings, whichever has enough first.

With locks and condition variables, there's no way to combine two functions that wait. Each
one goes to sleep inside, on its own condition. You'd have to open both up and write a third
one that knows about everything.

Here you need one word:

```haskell
withdraw checking 50 `orElse` withdraw savings 50
```

If the first transaction would wait, `orElse` undoes it and tries the second. If that one
would wait too, the whole thing waits, for *any* variable that either of them has read.

You know this shape from aspect 06, where a parser tried one thing or else another. `STM` is
an `Alternative` as well: `<|>` is `orElse`, and `empty` is `retry`.

## The problem

- `whichever` does the first transaction if it's ready, or else the second, and says which
  one it was.
- `payFromAny` pays from the first account in the list that has enough, and gives its name.
  If the list is empty, no account will ever have enough, so it's never ready.
- `unlessStopped` does something that may have to wait, but gives `Nothing` once `stop` is
  True. If it's ready *and* stopped, it does it.

Use `withdraw` as it is. You won't need to look at how it works.

## The interface

```haskell
whichever     :: STM a -> STM b -> STM (Either a b)
payFromAny    :: [(String, Account)] -> Int -> STM String
unlessStopped :: TVar Bool -> STM a -> STM (Maybe a)
```

## Hints

- `orElse` needs two transactions of the same type. `fmap` can change their results first.
- `payFromAny` turns a list of accounts into a list of transactions, and folds that.

## Try it yourself

`registerDelay` gives a variable that turns True after some microseconds. So
`unlessStopped` is also a timeout, for any transaction there is:

```
$ ./check --ghci 08/07
ghci> import Control.Concurrent.STM
ghci> account <- newTVarIO 0 :: IO Account
ghci> timer <- registerDelay 2000000
ghci> atomically (unlessStopped timer (withdraw account 5))
Nothing
```

## Run the tests

From `languages/haskell/`:

```bash
./check 08/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex07WhicheverComesFirst.hs`.
