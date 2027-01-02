module A02.Ex02Shapes where

data Shape
  = Circle Double -- radius
  | Rectangle Double Double -- width and height
  | Triangle Double Double Double -- the lengths of the sides
  | Group [Shape] -- any number of shapes, treated as one
  deriving (Eq, Show)

area :: Shape -> Double
area (Circle r) = pi * r * r
area (Rectangle w h) = w * h
area (Triangle a b c) = sqrt (s * (s - a) * (s - b) * (s - c))
  where
    s = (a + b + c) / 2
area (Group shapes) = _

-- | The same shape with every length multiplied by a factor.
scale :: Double -> Shape -> Shape
scale factor (Circle r) = Circle (factor * r)
scale factor (Rectangle w h) = Rectangle (factor * w) (factor * h)
scale factor (Triangle a b c) = Triangle (factor * a) (factor * b) (factor * c)
scale factor (Group shapes) = _
