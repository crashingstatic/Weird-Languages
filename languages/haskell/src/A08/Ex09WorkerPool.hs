module A08.Ex09WorkerPool where

import Control.Concurrent (forkIO)
import Control.Concurrent.STM
import Control.Monad (replicateM_)

-- TASK: write this function. PROBLEM.md gives its type.
--   pool   do some jobs with a number of workers, and all the jobs that come out of them
