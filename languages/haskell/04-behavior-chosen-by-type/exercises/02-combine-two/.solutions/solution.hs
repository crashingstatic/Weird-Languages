module A04.Ex02CombineTwo where

-- | The smallest and largest number seen so far, if there were any.
data Spread
  = NoNumbers
  | Spread Int Int
  deriving (Eq, Show)

-- Combining is the whole idea of this type. Once we've said how to combine two, and what
-- to start from, mconcat can combine any number of them.
--
-- Without `NoNumbers`, `mempty` would have to be a real spread, and any number you choose
-- would show up in someone's answer.

instance Semigroup Spread where
  NoNumbers <> other = other
  other <> NoNumbers = other
  Spread low high <> Spread low' high' = Spread (min low low') (max high high')

instance Monoid Spread where
  mempty = NoNumbers

-- | The spread of a whole list.
spreadOf :: [Int] -> Spread
spreadOf numbers = mconcat (map (\n -> Spread n n) numbers)
