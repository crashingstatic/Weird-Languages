module A02.Ex01TrafficLight where

-- | A light is one of these three values, and nothing else.
data Light = Red | Yellow | Green
  deriving (Eq, Show)

-- | The light that comes after this one.
next :: Light -> Light
next Red = Green
next Green = Yellow
next Yellow = _

-- | The light that comes before this one.
previous :: Light -> Light
previous = _

-- | May a car drive through? Only on green.
canGo :: Light -> Bool
canGo Green = True
canGo Yellow = False
canGo Red = False
