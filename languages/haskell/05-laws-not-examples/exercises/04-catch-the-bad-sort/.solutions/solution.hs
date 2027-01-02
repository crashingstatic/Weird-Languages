module A05.Ex04CatchTheBadSort where

-- The law never says how to sort. It says what a sorted version of xs is: in order, and
-- with every number as often as before.

-- | What must be true of every sorting function, for every list?
sortLaw :: ([Int] -> [Int]) -> [Int] -> Bool
sortLaw sorter xs = inOrder && sameNumbers
  where
    ys = sorter xs
    inOrder = and (zipWith (<=) ys (drop 1 ys))
    sameNumbers = all (\n -> count n xs == count n ys) (xs ++ ys)
    count n = length . filter (== n)
