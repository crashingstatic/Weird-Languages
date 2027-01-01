module A01.Ex03WalkAList where

-- | How many items pass the test?
countWhere :: (a -> Bool) -> [a] -> Int
countWhere _ [] = 0
countWhere test (x : xs)
  | test x = 1 + countWhere test xs
  | otherwise = countWhere test xs

-- | How many items are larger than the item just before them?
climbs :: [Int] -> Int
climbs (x : y : rest)
  | x < y = _
  | otherwise = _
climbs _ = _
