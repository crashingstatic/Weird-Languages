module A03.Ex02FibsFromFibs where

-- Both lists are defined with themselves. That works because each item needs only items
-- that come before it, and those already exist by the time anyone asks.

-- | 0, 1, 1, 2, 3, 5, 8, and so on. Each number is the sum of the two before it.
fibs :: [Integer]
fibs = 0 : 1 : zipWith (+) fibs (drop 1 fibs)

-- | The sum so far, after each item. runningTotals [3, 1, 4] is [3, 4, 8].
runningTotals :: [Int] -> [Int]
runningTotals xs = totals
  where
    totals = zipWith (+) xs (0 : totals)
