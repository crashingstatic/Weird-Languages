module A08.Ex06WaitForFunds where

import Control.Concurrent.STM (STM, TVar, modifyTVar', readTVar, retry, writeTVar)

-- | An account is a variable that many threads can use at once. It holds the balance.
type Account = TVar Int

-- | Add money to an account.
deposit :: Account -> Int -> STM ()
deposit account amount = modifyTVar' account (+ amount)

-- Nobody has to signal this thread. `retry` knows which variables we've read, and starts the
-- transaction again when one of them changes.

-- | Take money from an account. If there isn't enough, wait until there is.
withdraw :: Account -> Int -> STM ()
withdraw account amount = do
  balance <- readTVar account
  if balance < amount
    then retry
    else writeTVar account (balance - amount)

-- Two finished transactions make a bigger one, which still happens all at once. With locks
-- you'd have to know which ones the two parts take, and in which order.

-- | Move money from the first account to the second. Waits until there's enough. An account
-- can also pay itself, which changes nothing.
transfer :: Account -> Account -> Int -> STM ()
transfer from to amount = do
  withdraw from amount
  deposit to amount

-- In Clojure, the first payment would stay, because `false` isn't a failure. `retry` undoes
-- the whole transaction.

-- | Pay all of these people from one account. Waits until there's enough for everybody.
payAll :: Account -> [(Account, Int)] -> STM ()
payAll from payments = mapM_ (\(to, amount) -> transfer from to amount) payments

-- | How much is in all of these accounts together?
total :: [Account] -> STM Int
total accounts = sum <$> traverse readTVar accounts
