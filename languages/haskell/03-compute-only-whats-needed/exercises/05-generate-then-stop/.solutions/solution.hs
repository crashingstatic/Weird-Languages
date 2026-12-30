module A03.Ex05GenerateThenStop where

-- `within` is the "when do we stop?" half of a loop, with the other half missing. It works
-- for any list of guesses, wherever they come from.

-- | The first item that is within `tolerance` of the item before it. If the list ends
-- first, the last item.
within :: Double -> [Double] -> Double
within tolerance (a : b : rest)
  | abs (a - b) <= tolerance = b
  | otherwise = within tolerance (b : rest)
within _ items = last items

-- | Better and better guesses for the square root of a number, starting from 1.
guesses :: Double -> [Double]
guesses n = iterate (\guess -> (guess + n / guess) / 2) 1

-- | The square root of a number.
squareRoot :: Double -> Double -> Double
squareRoot tolerance n = within tolerance (guesses n)

-- | Better and better guesses for the slope of a function at x.
slopes :: (Double -> Double) -> Double -> [Double]
slopes f x = map slope (iterate (/ 2) 1)
  where
    slope h = (f (x + h) - f x) / h

-- | The slope of a function at x.
slopeAt :: Double -> (Double -> Double) -> Double -> Double
slopeAt tolerance f x = within tolerance (slopes f x)
