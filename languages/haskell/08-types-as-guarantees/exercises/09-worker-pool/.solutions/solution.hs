module A08.Ex09WorkerPool where

import Control.Concurrent (forkIO)
import Control.Concurrent.STM
import Control.Monad (replicateM_)

-- The hard question is when to stop. An empty queue isn't enough, because a busy worker may
-- still add to it. So a worker that finds nothing to do has two cases: nobody is busy, and
-- it's all over, or somebody is, and it waits. `retry` is the waiting. It wakes up when the
-- queue or the number of busy workers changes, and nobody has to remember to signal it.

pool :: Int -> (job -> IO ([job], [result])) -> [job] -> IO [result]
pool workers work jobs = do
  queue <- newTVarIO jobs
  busy <- newTVarIO (0 :: Int)
  results <- newTVarIO []
  let next = do
        waiting <- readTVar queue
        case waiting of
          job : rest -> do
            writeTVar queue rest
            modifyTVar' busy (+ 1)
            pure (Just job)
          [] -> do
            finished
            pure Nothing

      -- Waits until there's nothing left to do.
      finished = do
        waiting <- readTVar queue
        stillBusy <- readTVar busy
        check (null waiting && stillBusy == 0)

      -- New jobs arrive in the same transaction that says this worker is no longer busy. In
      -- two steps, the others could see an empty queue and nobody busy, and go home.
      done (new, found) = do
        modifyTVar' queue (new ++)
        modifyTVar' results (found ++)
        modifyTVar' busy (subtract 1)

      worker = do
        job <- atomically next
        case job of
          Nothing -> pure ()
          Just j -> do
            outcome <- work j
            atomically (done outcome)
            worker
  replicateM_ workers (forkIO worker)
  atomically (finished >> readTVar results)
