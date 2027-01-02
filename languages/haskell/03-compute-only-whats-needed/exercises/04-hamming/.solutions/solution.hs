module A03.Ex04Hamming where

-- | Combine two ordered lists into one ordered list. A number that's in both appears once.
merge :: [Integer] -> [Integer] -> [Integer]
merge [] ys = ys
merge xs [] = xs
merge (x : xs) (y : ys)
  | x < y = x : merge xs (y : ys)
  | x > y = y : merge (x : xs) ys
  | otherwise = x : merge xs ys

-- This says what the list *is*: 1, and then every member times 2, 3 or 5. The program
-- never decides how far to look ahead, or how many candidates to keep.

-- | Every number whose only prime factors are 2, 3 and 5, in order, starting from 1.
hamming :: [Integer]
hamming = 1 : merge (times 2) (merge (times 3) (times 5))
  where
    times n = map (* n) hamming
