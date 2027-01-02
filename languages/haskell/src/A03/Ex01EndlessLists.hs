module A03.Ex01EndlessLists where

-- | n, n + 1, n + 2, and so on forever.
countFrom :: Int -> [Int]
countFrom n = n : _

-- | 1, 2, 4, 8, and so on forever.
powersOfTwo :: [Integer]
powersOfTwo = iterate _ 1

-- | Every square number below a limit.
squaresBelow :: Int -> [Int]
squaresBelow limit = _ (< limit) (map (\n -> n * n) (countFrom 0))
