module A01.Ex02GuardsAndPatterns where

-- Each guard is its own equation with a condition attached: "clamp low high x equals low,
-- when x < low". The first one that holds is the one that counts.

-- | Move a number into the range from `low` to `high`.
clamp :: Int -> Int -> Int -> Int
clamp low high x
  | x < low = low
  | x > high = high
  | otherwise = x

-- | "Fizz" for multiples of 3, "Buzz" for multiples of 5, "FizzBuzz" for both, and the
-- number itself for everything else.
fizzBuzz :: Int -> String
fizzBuzz n = label (n `mod` 3) (n `mod` 5)
  where
    -- These four lines are a table. You can check it's complete by looking at it.
    label 0 0 = "FizzBuzz"
    label 0 _ = "Fizz"
    label _ 0 = "Buzz"
    label _ _ = show n
