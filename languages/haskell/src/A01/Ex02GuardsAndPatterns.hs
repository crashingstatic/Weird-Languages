module A01.Ex02GuardsAndPatterns where

-- | Move a number into the range from `low` to `high`.
clamp :: Int -> Int -> Int -> Int
clamp low high x
  | _ = low
  | _ = high
  | otherwise = x

-- | "Fizz" for multiples of 3, "Buzz" for multiples of 5, "FizzBuzz" for both, and the
-- number itself for everything else.
fizzBuzz :: Int -> String
fizzBuzz n = label (n `mod` 3) (n `mod` 5)
  where
    -- Here `_` is a pattern that matches anything. It isn't a blank.
    label _ _ = "FizzBuzz"
    label _ _ = "Fizz"
    label _ _ = "Buzz"
    label _ _ = show n
