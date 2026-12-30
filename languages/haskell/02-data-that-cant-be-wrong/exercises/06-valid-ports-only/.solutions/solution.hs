module A02.Ex06ValidPortsOnly
  ( Port, -- the type, but not its constructor
    makePort,
    portNumber,
    nextPort,
  )
where

-- The check happens once, in makePort. After that, the type is the proof: a function that
-- takes a Port doesn't check it, because no other module can make a bad one.

-- | A TCP port that is known to be valid.
newtype Port = Port Int
  deriving (Eq, Ord, Show)

-- | The only way in: a number from 1 to 65535 becomes a port.
makePort :: Int -> Maybe Port
makePort n
  | n >= 1 && n <= 65535 = Just (Port n)
  | otherwise = Nothing

portNumber :: Port -> Int
portNumber (Port n) = n

-- This module can still use the constructor, so it has to be careful. Going through
-- makePort means there's only one place to get it right.

-- | The port after this one, if there is one.
nextPort :: Port -> Maybe Port
nextPort (Port n) = makePort (n + 1)
