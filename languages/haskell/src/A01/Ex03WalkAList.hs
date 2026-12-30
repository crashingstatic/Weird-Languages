module A01.Ex03WalkAList where

-- | How many items pass the test?
countWhere :: (a -> Bool) -> [a] -> Int
countWhere _ [] = 0
countWhere test (x : xs)
  | test x = _ -- TASK: `x` passes. What's the count for the whole list?
  | otherwise = _ -- TASK: `x` doesn't pass.
