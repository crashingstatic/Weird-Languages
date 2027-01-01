module A01.Ex01FirstEquations where

-- Nothing here "runs" and then "returns". Each line says that two things are equal, so
-- you can swap one side for the other wherever it appears.

-- | The area of a rectangle.
area :: Int -> Int -> Int
area width height = width * height

-- Swap the call for its body, and you get 2 * (width + height).

-- | The distance around a rectangle, as one call of `area`.
perimeter :: Int -> Int -> Int
perimeter width height = area 2 (width + height)
