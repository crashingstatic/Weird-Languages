module A08.Ex10ParallelSearch where

import A03.Ex09TreeOfChoices (Tree (..))
import A08.Ex09WorkerPool (pool)
import Control.Exception (evaluate)
import Data.List (sortOn)

-- The workers finish in a different order each time. So each answer carries the way that
-- leads to it, with False for left and True for right. Sorted by that, the answers are in
-- the order in which dfs would have found them.

dfsWith :: Int -> Tree a -> IO [a]
dfsWith workers tree = map snd . sortOn fst <$> pool workers visit [([], tree)]
  where
    visit (way, Fork left right) = pure ([(way ++ [False], left), (way ++ [True], right)], [])
    visit (_, Dead) = pure ([], [])
    visit (way, Leaf a) = do
      -- Without this, the answer would be a promise to work it out later, and whoever
      -- reads the list would do all the work alone.
      answer <- evaluate a
      pure ([], [(way, answer)])
