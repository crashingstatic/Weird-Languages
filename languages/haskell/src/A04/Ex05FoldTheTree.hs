module A04.Ex05FoldTheTree where

import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex02CombineTwo (Spread (..))
import Data.Monoid (Any (..))

-- | Turn every answer into something that can be combined, and combine them all, from left
-- to right.
instance Foldable Tree where
  foldMap = _

-- Write the other two with foldMap.

-- | The smallest and largest answer.
spreadOfTree :: Tree Int -> Spread
spreadOfTree = _

-- | Does any answer pass the test?
anyAnswer :: (a -> Bool) -> Tree a -> Bool
anyAnswer = _
