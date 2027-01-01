module A02.Ex07SearchTree where

-- | Everything on the left of a Node is smaller than its value, and everything on the
-- right is larger. Nothing appears twice.
data SearchTree a
  = Empty
  | Node (SearchTree a) a (SearchTree a)
  deriving (Eq, Show)

-- | Add a value. A value that's already there changes nothing.
insert :: Ord a => a -> SearchTree a -> SearchTree a
insert = _

member :: Ord a => a -> SearchTree a -> Bool
member = _

-- | Every value, from smallest to largest.
toSortedList :: SearchTree a -> [a]
toSortedList = _

fromList :: Ord a => [a] -> SearchTree a
fromList = _

-- | Take a value out. A value that isn't there changes nothing.
delete :: Ord a => a -> SearchTree a -> SearchTree a
delete = _
