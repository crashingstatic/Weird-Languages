module A01.Ex02GuardsAndPatterns where

-- | Move a number into the range from `low` to `high`.
clamp :: Int -> Int -> Int -> Int
clamp low high x
  | x < low = low
  | _ = high -- TASK: when is the answer `high`?
  | otherwise = x

-- | "Fizz" for multiples of 3, "Buzz" for multiples of 5, "FizzBuzz" for both, and the
-- number itself for everything else.
fizzBuzz :: Int -> String
fizzBuzz n = label (n `mod` 3) (n `mod` 5)
  where
    -- An underscore on the LEFT of `=` means "anything". It isn't a blank.
    label 0 0 = "FizzBuzz"
    label 0 _ = "Fizz"
    label _ 0 = _ -- TASK: only the second remainder is 0
    label _ _ = _ -- TASK: neither remainder is 0
