module A04.Ex06MapTheTree where

import A02.Ex07SearchTree (SearchTree, fromList, toSortedList)
import A03.Ex09TreeOfChoices (Tree (..))

-- | Change every answer, and keep the shape of the tree.
instance Functor Tree where
  fmap = _

-- | Show everything inside a list, a Maybe, a Tree or any other Functor.
showAll :: (Functor f, Show a) => f a -> f String
showAll = _

-- | Change every value in a search tree. The result must be a valid search tree too.
mapSearchTree :: Ord b => (a -> b) -> SearchTree a -> SearchTree b
mapSearchTree = _
