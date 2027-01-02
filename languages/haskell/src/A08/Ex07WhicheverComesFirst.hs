module A08.Ex07WhicheverComesFirst where

import A08.Ex06WaitForFunds (Account, withdraw)
import Control.Concurrent.STM (STM, TVar, orElse, readTVar, retry)

-- | Do the first one if it's ready, or else the second. Waits if neither is.
whichever :: STM a -> STM b -> STM (Either a b)
whichever first second = _

-- | Pay from the first of these accounts that has enough money, and give its name. Waits
-- until one of them does.
payFromAny :: [(String, Account)] -> Int -> STM String
payFromAny accounts amount = _

-- | Do something, or give Nothing if it isn't ready and `stop` is True. Waits as long as it
-- isn't ready and `stop` is False.
unlessStopped :: TVar Bool -> STM a -> STM (Maybe a)
unlessStopped stop action = _
