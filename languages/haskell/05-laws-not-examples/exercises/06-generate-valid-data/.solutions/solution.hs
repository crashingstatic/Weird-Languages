module A05.Ex06GenerateValidData where

import A02.Ex07SearchTree (SearchTree (..), fromList, member, toSortedList)
import Test.QuickCheck

-- | Does this tree keep the promise of a search tree? Everything on the left of a value is
-- smaller, and everything on the right is larger.
valid :: SearchTree Int -> Bool
valid tree = and (zipWith (<) values (drop 1 values))
  where
    values = toSortedList tree

-- We don't make random trees and throw away the invalid ones. Almost all of them would be
-- invalid, and the few that aren't would be tiny. We start from data that can't be wrong.

-- | Random search trees. Every one is valid, and most aren't tiny.
searchTrees :: Gen (SearchTree Int)
searchTrees = fmap fromList arbitrary

-- | What must be true of every `insert`? The new tree is valid, and it holds the old
-- values, the new one, and nothing else.
insertLaw :: (Int -> SearchTree Int -> SearchTree Int) -> Property
insertLaw insertInto = forAll searchTrees correct
  where
    correct :: SearchTree Int -> Int -> Bool
    correct before new =
      valid after
        && member new after
        && all (`member` after) (toSortedList before)
        && all (\n -> n == new || member n before) (toSortedList after)
      where
        after = insertInto new before
