module A01.Ex03WalkAList where

-- There's no counter that changes. The answer for a whole list is defined by the answer
-- for a shorter one, and every list ends, so every calculation ends too.

-- | How many items pass the test?
countWhere :: (a -> Bool) -> [a] -> Int
countWhere _ [] = 0
countWhere test (x : xs)
  | test x = 1 + countWhere test xs
  | otherwise = countWhere test xs

-- `y` goes back on the list, because the next item has to be compared with it. The last
-- equation gets the lists with one item, and the empty one.

-- | How many items are larger than the item just before them?
climbs :: [Int] -> Int
climbs (x : y : rest)
  | x < y = 1 + climbs (y : rest)
  | otherwise = climbs (y : rest)
climbs _ = 0
