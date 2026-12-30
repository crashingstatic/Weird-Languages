module A06.Ex06MultipleDwelling where

import Control.Monad (guard)

-- | The floor that each person lives on.
data Building = Building {baker, cooper, fletcher, miller, smith :: Int}
  deriving (Eq, Show)

-- | Every way to put the five on floors 1 to 5, with nobody sharing.
arrangements :: [Building]
arrangements = _

-- | The arrangements that follow the rules of the puzzle.
dwellings :: [Building]
dwellings = _
