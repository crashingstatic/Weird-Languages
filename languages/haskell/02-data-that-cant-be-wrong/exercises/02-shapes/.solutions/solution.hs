module A02.Ex02Shapes where

data Shape
  = Circle Double -- radius
  | Rectangle Double Double -- width and height
  | Triangle Double Double Double -- the lengths of the sides
  | Group [Shape] -- any number of shapes, treated as one
  deriving (Eq, Show)

-- A pattern does two jobs at once: it asks which shape this is, and it names the data
-- that only that shape has. You can't read a circle's height by mistake, because no
-- pattern would give it to you.
--
-- `Group` refers to the type that it belongs to, so `area` and `scale` call themselves for
-- what's inside. Nothing special is needed for a group in a group.

area :: Shape -> Double
area (Circle r) = pi * r * r
area (Rectangle w h) = w * h
area (Triangle a b c) = sqrt (s * (s - a) * (s - b) * (s - c))
  where
    s = (a + b + c) / 2
area (Group shapes) = sum (map area shapes)

-- | The same shape with every length multiplied by a factor.
scale :: Double -> Shape -> Shape
scale factor (Circle r) = Circle (factor * r)
scale factor (Rectangle w h) = Rectangle (factor * w) (factor * h)
scale factor (Triangle a b c) = Triangle (factor * a) (factor * b) (factor * c)
scale factor (Group shapes) = Group (map (scale factor) shapes)
