module A04.Ex06MapTheTree where

import A02.Ex07SearchTree (SearchTree, fromList, toSortedList)
import A03.Ex09TreeOfChoices (Tree (..))

-- | Change every answer, and keep the shape of the tree.
instance Functor Tree where
  fmap f (Leaf a) = Leaf (f a)
  fmap f (Fork left right) = Fork (fmap f left) (fmap f right)
  fmap _ Dead = Dead

-- | Show everything inside a list, a Maybe, a Tree or any other Functor.
showAll :: (Functor f, Show a) => f a -> f String
showAll = fmap show

-- A search tree can't be a Functor. fmap must keep the shape, and it must accept every
-- function, including ones that change the order. Here the values decide the shape, so we
-- have to build a new tree, and that needs `Ord b`.

-- | Change every value in a search tree. The result must be a valid search tree too.
mapSearchTree :: Ord b => (a -> b) -> SearchTree a -> SearchTree b
mapSearchTree f = fromList . map f . toSortedList
