module A08.Ex01Units where

-- Two types without any values. They're only ever used inside other types.

data Meters

data Feet

-- | A length in some unit. The unit isn't stored anywhere. It's only in the type.
newtype Length unit = Length Double
  deriving (Eq, Show)

-- The code below is fine except for two blanks. The types aren't. They're so loose that
-- you can add meters to feet. Replace the type variables with something better.

meters :: Double -> Length a
meters = Length

feet :: Double -> Length a
feet = Length

add :: Length a -> Length b -> Length c
add (Length x) (Length y) = Length (x + y)

-- | One foot is 0.3048 meters.
toMeters :: Length a -> Length b
toMeters (Length n) = _

toFeet :: Length a -> Length b
toFeet (Length n) = _
