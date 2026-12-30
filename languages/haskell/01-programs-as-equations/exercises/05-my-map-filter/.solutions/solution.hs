module A01.Ex05MyMapFilter where

-- Both have the same skeleton as countWhere: one equation for [], one for (x : xs), and
-- the answer for xs used inside the answer for the whole list.

-- | Apply a function to every item.
myMap :: (a -> b) -> [a] -> [b]
myMap _ [] = []
myMap f (x : xs) = f x : myMap f xs

-- | Keep the items that pass the test, in their original order.
myFilter :: (a -> Bool) -> [a] -> [a]
myFilter _ [] = []
myFilter test (x : xs)
  | test x = x : myFilter test xs
  | otherwise = myFilter test xs
