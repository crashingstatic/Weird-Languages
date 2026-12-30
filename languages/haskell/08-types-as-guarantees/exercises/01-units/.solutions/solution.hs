module A08.Ex01Units where

-- Two types without any values. They're only ever used inside other types.

data Meters

data Feet

-- | A length in some unit. The unit isn't stored anywhere. It's only in the type.
newtype Length unit = Length Double
  deriving (Eq, Show)

meters :: Double -> Length Meters
meters = Length

feet :: Double -> Length Feet
feet = Length

-- `add` works for every unit, but it's the same unit in all three places.

add :: Length unit -> Length unit -> Length unit
add (Length x) (Length y) = Length (x + y)

-- The two conversions are the only way from one unit to the other.

-- | One foot is 0.3048 meters.
toMeters :: Length Feet -> Length Meters
toMeters (Length n) = Length (n * 0.3048)

toFeet :: Length Meters -> Length Feet
toFeet (Length n) = Length (n / 0.3048)
