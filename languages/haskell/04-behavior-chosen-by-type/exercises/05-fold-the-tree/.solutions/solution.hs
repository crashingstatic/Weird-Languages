module A04.Ex05FoldTheTree where

import A03.Ex09TreeOfChoices (Tree (..))
import A04.Ex02CombineTwo (Spread (..))
import Data.Monoid (Any (..))

-- This says how to visit the answers, and nothing about what to do with them. The Monoid
-- decides that, so one definition gives us sums, searches, lists and more.

-- | Turn every answer into something that can be combined, and combine them all, from left
-- to right.
instance Foldable Tree where
  foldMap f (Leaf a) = f a
  foldMap f (Fork left right) = foldMap f left <> foldMap f right
  foldMap _ Dead = mempty

-- | The smallest and largest answer.
spreadOfTree :: Tree Int -> Spread
spreadOfTree = foldMap (\n -> Spread n n)

-- | Does any answer pass the test?
anyAnswer :: (a -> Bool) -> Tree a -> Bool
anyAnswer test = getAny . foldMap (Any . test)
