-- | For tests about code that waits, or that runs in several threads. You don't need to read
-- it.
module Threads (Running, start, isWaiting, result, Meeting, newMeeting, meet) where

import Control.Concurrent (forkIO, threadDelay)
import Control.Concurrent.MVar
import Control.Exception (SomeException, throwIO, try)

-- | Something that was started in another thread.
newtype Running a = Running (MVar (Either SomeException a))

start :: IO a -> IO (Running a)
start action = do
  end <- newEmptyMVar
  _ <- forkIO (try action >>= putMVar end)
  pure (Running end)

-- | Is it still not finished after a short while?
isWaiting :: Running a -> IO Bool
isWaiting (Running end) = threadDelay 50_000 >> isEmptyMVar end

-- | Wait for the result. If the thread failed, this fails in the same way.
result :: Running a -> IO a
result (Running end) = readMVar end >>= either throwIO pure

-- | A place where two threads wait for each other. One thread alone can never get past it.
data Meeting = Meeting (MVar ()) (MVar ())

newMeeting :: IO Meeting
newMeeting = Meeting <$> newEmptyMVar <*> newEmptyMVar

-- | Wait here for the other one. One side must say True, and the other False.
meet :: Meeting -> Bool -> IO ()
meet (Meeting first second) isFirst
  | isFirst = putMVar first () >> takeMVar second
  | otherwise = putMVar second () >> takeMVar first
