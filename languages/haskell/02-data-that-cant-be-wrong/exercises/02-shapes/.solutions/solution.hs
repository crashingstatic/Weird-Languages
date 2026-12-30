module A02.Ex02Shapes where

data Shape
  = Circle Double -- radius
  | Rectangle Double Double -- width and height
  | Triangle Double Double Double -- the lengths of the sides
  deriving (Eq, Show)

-- A pattern does two jobs at once: it asks which shape this is, and it names the data
-- that only that shape has. You can't read a circle's height by mistake, because no
-- pattern would give it to you.

area :: Shape -> Double
area (Circle r) = pi * r * r
area (Rectangle w h) = w * h
area (Triangle a b c) = sqrt (s * (s - a) * (s - b) * (s - c))
  where
    s = (a + b + c) / 2

-- | The same shape with every length multiplied by a factor.
scale :: Double -> Shape -> Shape
scale factor (Circle r) = Circle (factor * r)
scale factor (Rectangle w h) = Rectangle (factor * w) (factor * h)
scale factor (Triangle a b c) = Triangle (factor * a) (factor * b) (factor * c)
