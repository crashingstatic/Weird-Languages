module A03.Ex01EndlessLists where

-- countFrom never finishes, and that's fine. It's a description of a list, and nothing is
-- computed until someone asks for the next item.

-- | n, n + 1, n + 2, and so on forever.
countFrom :: Int -> [Int]
countFrom n = n : countFrom (n + 1)

-- | 1, 2, 4, 8, and so on forever.
powersOfTwo :: [Integer]
powersOfTwo = iterate (* 2) 1

-- `filter` has the right type too, but it would search forever for more small squares.
-- We know that squares only grow, and takeWhile uses that.

-- | Every square number below a limit.
squaresBelow :: Int -> [Int]
squaresBelow limit = takeWhile (< limit) (map (\n -> n * n) (countFrom 0))
