module A08.Ex10ParallelSearch where

import A03.Ex09TreeOfChoices (Tree (..))
import A08.Ex09WorkerPool (pool)
import Control.Exception (evaluate)
import Data.List (sortOn)

-- TASK: write this function. PROBLEM.md gives its type.
--   dfsWith   the same list as `dfs`, found by a number of workers
