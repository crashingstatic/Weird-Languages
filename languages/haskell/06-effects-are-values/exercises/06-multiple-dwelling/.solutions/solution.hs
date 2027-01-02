module A06.Ex06MultipleDwelling where

import Control.Monad (guard)

-- | The floor that each person lives on.
data Building = Building {baker, cooper, fletcher, miller, smith :: Int}
  deriving (Eq, Show)

-- For a list, `x <- items` means "for every item". There's no search here: we say what a
-- solution looks like, and >>= for lists goes through all the possibilities.

-- | Every way to put the five on floors 1 to 5, with nobody sharing.
arrangements :: [Building]
arrangements = do
  b <- floors
  c <- floors `without` [b]
  f <- floors `without` [b, c]
  m <- floors `without` [b, c, f]
  s <- floors `without` [b, c, f, m]
  pure (Building b c f m s)
  where
    floors = [1 .. 5]
    without xs taken = filter (`notElem` taken) xs

-- | The arrangements that follow the rules of the puzzle.
dwellings :: [Building]
dwellings = do
  home <- arrangements
  guard (baker home /= 5)
  guard (cooper home /= 1)
  guard (fletcher home /= 5 && fletcher home /= 1)
  guard (miller home > cooper home)
  guard (not (smith home `nextTo` fletcher home))
  guard (not (fletcher home `nextTo` cooper home))
  pure home
  where
    a `nextTo` b = abs (a - b) == 1
