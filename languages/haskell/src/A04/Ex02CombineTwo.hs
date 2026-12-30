module A04.Ex02CombineTwo where

-- | The smallest and largest number seen so far, if there were any.
data Spread
  = NoNumbers
  | Spread Int Int
  deriving (Eq, Show)

instance Semigroup Spread where
  NoNumbers <> other = other
  other <> NoNumbers = _
  Spread low high <> Spread low' high' = Spread _ _

instance Monoid Spread where
  mempty = _

-- | The spread of a whole list.
spreadOf :: [Int] -> Spread
spreadOf numbers = mconcat (map (\n -> Spread n n) numbers)
