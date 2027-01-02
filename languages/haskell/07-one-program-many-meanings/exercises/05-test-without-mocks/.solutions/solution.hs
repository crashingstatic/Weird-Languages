module A07.Ex05TestWithoutMocks where

import Control.Monad.State (State, get, put, runState)
import GHC.Clock (getMonotonicTime)

-- | What the code below needs from the outside world.
class Monad m => Host m where
  -- | The time, in seconds.
  currentTime :: m Int

  -- | Write a line to the log.
  record :: String -> m ()

-- | The real thing.
instance Host IO where
  currentTime = fmap round getMonotonicTime
  record = putStrLn

-- These two don't know whether they're in production or in a test. They can't, because `m`
-- could be anything that is a Host.

-- | Is a session still good? It lasts for 3600 seconds from the time it started. If it's
-- too old, log "session of <user> expired".
checkSession :: Host m => String -> Int -> m Bool
checkSession user started = do
  now <- currentTime
  if now - started <= 3600
    then pure True
    else do
      record ("session of " ++ user ++ " expired")
      pure False

-- | Do something, and log how long it took: "<label> took <n>s".
timed :: Host m => String -> m a -> m a
timed label action = do
  before <- currentTime
  result <- action
  after <- currentTime
  record (label ++ " took " ++ show (after - before) ++ "s")
  pure result

-- | A pretend host. Its state is the times that the clock will show, and the lines logged
-- so far.
newtype Fake a = Fake (State ([Int], [String]) a)
  deriving (Functor, Applicative, Monad)

-- The pretend world is a pair in a State. There's nothing to set up or reset, and an hour
-- passes when the list says so.

-- | Each look at the clock takes the next time from the list. The last one stays.
instance Host Fake where
  currentTime = Fake $ do
    (times, logged) <- get
    case times of
      [] -> pure 0
      [time] -> pure time
      time : later -> do
        put (later, logged)
        pure time
  record line = Fake $ do
    (times, logged) <- get
    put (times, logged ++ [line])

-- | Run something on the pretend host, with these times on its clock. Gives the result and
-- the log.
simulate :: [Int] -> Fake a -> (a, [String])
simulate times (Fake action) = (result, logged)
  where
    (result, (_, logged)) = runState action (times, [])
