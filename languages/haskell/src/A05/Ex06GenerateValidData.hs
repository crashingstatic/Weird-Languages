module A05.Ex06GenerateValidData where

import A02.Ex07SearchTree (SearchTree (..), fromList, member, toSortedList)
import Test.QuickCheck

-- | Does this tree keep the promise of a search tree? Everything on the left of a value is
-- smaller, and everything on the right is larger.
valid :: SearchTree Int -> Bool
valid tree = _

-- | Random search trees. Every one is valid, and most aren't tiny.
searchTrees :: Gen (SearchTree Int)
searchTrees = _

-- | What must be true of every `insert`? The new tree is valid, and it holds the old
-- values, the new one, and nothing else.
insertLaw :: (Int -> SearchTree Int -> SearchTree Int) -> Property
insertLaw insertInto = forAll searchTrees correct
  where
    correct :: SearchTree Int -> Int -> Bool
    correct before new = _
