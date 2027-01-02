{-# LANGUAGE DataKinds #-}

module Capstone.M8Parallel where

import A02.Ex09Statements (Program)
import A03.Ex09TreeOfChoices (Tree (..), cutoff)
import A03.Ex10Bisect (Interval)
import A08.Ex08ConfirmedFindings (Finding, Status (..))
import A08.Ex10ParallelSearch (dfsWith)
import Capstone.M5Prune (livePaths)
import Capstone.M6Confirm (firstPerAssert, predict, replay)

-- | The same list as `mapMaybe f (bfs tree)`, worked out by a number of workers.
bfsWith :: Int -> (a -> Maybe b) -> Tree a -> IO [b]
bfsWith workers f tree = _

-- | The same list as `findCrashes`, worked out by a number of workers.
findCrashesWith :: Int -> Interval -> Int -> Program -> IO [Finding Confirmed]
findCrashesWith workers range depth program = _
