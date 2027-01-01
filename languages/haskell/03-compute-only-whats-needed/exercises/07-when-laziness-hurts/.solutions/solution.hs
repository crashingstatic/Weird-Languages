module A03.Ex07WhenLazinessHurts where

-- A bang makes GHC compute a value before going on. Without it, `go` gets a longer and
-- longer note saying "add these up later", and never has a reason to do it. At the end, a
-- million additions wait for each other, and that takes a million levels of stack.
--
-- When should you worry about this? When you keep a running result over a long list, use
-- `foldl'` or bangs. Elsewhere, wait until you have a problem.

-- | The average of some numbers. The list isn't empty.
average :: [Int] -> Double
average = go 0 0
  where
    go :: Int -> Int -> [Int] -> Double
    go !total !count [] = fromIntegral total / fromIntegral count
    go !total !count (x : rest) = go (total + x) (count + 1) rest

-- foldl' does compute the pair at each step. But a pair is "computed" as soon as we know
-- it's a pair, whatever is inside it. The bangs reach the numbers.

-- | How many items pass the test, and how many don't.
tally :: (a -> Bool) -> [a] -> (Int, Int)
tally test = foldl' step (0, 0)
  where
    step (!yes, !no) x
      | test x = (yes + 1, no)
      | otherwise = (yes, no + 1)
