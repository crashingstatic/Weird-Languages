module A03.Ex07WhenLazinessHurts where

-- Both functions give the right answer for short lists. Both run out of memory on long
-- ones. Find out why, and fix them.

-- | The average of some numbers. The list isn't empty.
average :: [Int] -> Double
average = go 0 0
  where
    go :: Int -> Int -> [Int] -> Double
    go total count [] = fromIntegral total / fromIntegral count
    go total count (x : rest) = go (total + x) (count + 1) rest

-- | How many items pass the test, and how many don't.
tally :: (a -> Bool) -> [a] -> (Int, Int)
tally test = foldl' step (0, 0)
  where
    step (yes, no) x
      | test x = (yes + 1, no)
      | otherwise = (yes, no + 1)
