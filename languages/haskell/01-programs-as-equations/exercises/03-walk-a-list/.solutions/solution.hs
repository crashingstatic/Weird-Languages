module A01.Ex03WalkAList where

-- There's no counter that changes. The answer for a whole list is defined by the answer
-- for its tail, and every list ends in [], so every calculation ends too.

-- | How many items pass the test?
countWhere :: (a -> Bool) -> [a] -> Int
countWhere _ [] = 0
countWhere test (x : xs)
  | test x = 1 + countWhere test xs
  | otherwise = countWhere test xs
