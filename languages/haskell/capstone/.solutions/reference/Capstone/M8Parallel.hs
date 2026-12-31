{-# LANGUAGE DataKinds #-}

module Capstone.M8Parallel where

import A02.Ex09Statements (Program)
import A03.Ex09TreeOfChoices (Tree (..), cutoff)
import A03.Ex10Bisect (Interval)
import A08.Ex08ConfirmedFindings (Finding, Status (..))
import A08.Ex10ParallelSearch (dfsWith)
import Capstone.M5Prune (livePaths)
import Capstone.M6Confirm (firstPerAssert, predict, replay)
import Data.List (sortOn)
import Data.Maybe (catMaybes)

-- dfsWith gives the answers from left to right. bfs gives them level by level, and from left
-- to right inside each level. sortOn keeps the order of items that are equal, so sorting by
-- level is all that's missing.

-- | The same list as `mapMaybe f (bfs tree)`, worked out by a number of workers.
bfsWith :: Int -> (a -> Maybe b) -> Tree a -> IO [b]
bfsWith workers f tree = map snd . sortOn fst . catMaybes <$> dfsWith workers (levels 0 tree)
  where
    levels level (Fork left right) = Fork (levels (level + 1) left) (levels (level + 1) right)
    levels _ Dead = Dead
    -- `f a` goes into the leaf, so the worker that finds the leaf also does this work.
    levels level (Leaf a) = Leaf ((,) (level :: Int) <$> f a)

-- | The same list as `findCrashes`, worked out by a number of workers.
findCrashesWith :: Int -> Interval -> Int -> Program -> IO [Finding Confirmed]
findCrashesWith workers range depth program =
  firstPerAssert <$> bfsWith workers (\path -> predict range program path >>= replay program) tree
  where
    tree = cutoff depth (livePaths range program)
