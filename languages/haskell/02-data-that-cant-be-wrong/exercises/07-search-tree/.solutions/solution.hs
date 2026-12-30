module A02.Ex07SearchTree where

-- | Everything on the left of a Node is smaller than its value, and everything on the
-- right is larger. Nothing appears twice.
data SearchTree a
  = Empty
  | Node (SearchTree a) a (SearchTree a)
  deriving (Eq, Show)

-- The type refers to itself, so the functions do too. There's one equation for each
-- constructor, and one recursive call for each smaller tree we care about.

-- | Add a value. A value that's already there changes nothing.
insert :: Ord a => a -> SearchTree a -> SearchTree a
insert new Empty = Node Empty new Empty
insert new tree@(Node left x right)
  | new < x = Node (insert new left) x right
  | new > x = Node left x (insert new right)
  | otherwise = tree

member :: Ord a => a -> SearchTree a -> Bool
member _ Empty = False
member wanted (Node left x right)
  | wanted < x = member wanted left
  | wanted > x = member wanted right
  | otherwise = True

-- | Every value, from smallest to largest.
toSortedList :: SearchTree a -> [a]
toSortedList Empty = []
toSortedList (Node left x right) = toSortedList left ++ [x] ++ toSortedList right

fromList :: Ord a => [a] -> SearchTree a
fromList = foldr insert Empty
