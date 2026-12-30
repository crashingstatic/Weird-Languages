module A02.Ex06ValidPortsOnly
  ( Port (..), -- TASK: this exports the constructor too, so anyone can build a Port
    makePort,
    portNumber,
    nextPort,
  )
where

-- | A TCP port that is known to be valid.
newtype Port = Port Int
  deriving (Eq, Ord, Show)

-- | The only way in: a number from 1 to 65535 becomes a port.
makePort :: Int -> Maybe Port
makePort = _

portNumber :: Port -> Int
portNumber = _

-- | The port after this one, if there is one.
nextPort :: Port -> Maybe Port
nextPort = _
