module A02.Ex01TrafficLight where

-- | A light is one of these three values, and nothing else.
data Light = Red | Yellow | Green
  deriving (Eq, Show)

-- There's no default case and no "unknown light" error. The type has three values, each
-- function has three equations, and GHC checks that they match.

-- | The light that comes after this one.
next :: Light -> Light
next Red = Green
next Green = Yellow
next Yellow = Red

-- There are exactly three lights, so two steps forward are one step back. If someone adds
-- a fourth, GHC warns about `next` and `canGo`, but not about this.

-- | The light that comes before this one.
previous :: Light -> Light
previous = next . next

-- | May a car drive through? Only on green.
canGo :: Light -> Bool
canGo Green = True
canGo Yellow = False
canGo Red = False
