module A08.Ex06WaitForFunds where

import Control.Concurrent.STM (STM, TVar, modifyTVar', readTVar, retry, writeTVar)

-- | An account is a variable that many threads can use at once. It holds the balance.
type Account = TVar Int

-- | Add money to an account.
deposit :: Account -> Int -> STM ()
deposit account amount = _

-- | Take money from an account. If there isn't enough, wait until there is.
withdraw :: Account -> Int -> STM ()
withdraw account amount = _

-- | Move money from the first account to the second. Waits until there's enough. An account
-- can also pay itself, which changes nothing.
transfer :: Account -> Account -> Int -> STM ()
transfer from to amount = _

-- | Pay all of these people from one account. Waits until there's enough for everybody.
payAll :: Account -> [(Account, Int)] -> STM ()
payAll from payments = _

-- | How much is in all of these accounts together?
total :: [Account] -> STM Int
total accounts = _
