module A04.Ex07ManyAnswersOnePass where

import A04.Ex02CombineTwo (Spread (..))
import Data.Monoid (Sum (..))

-- | What we want to know about some numbers.
data Stats = Stats
  { count :: Sum Int,
    total :: Sum Int,
    spread :: Spread
  }
  deriving (Eq, Show)

-- Each field already knows how to combine with another of its kind. All that's left is to
-- line them up.

instance Semigroup Stats where
  Stats c t s <> Stats c' t' s' = Stats (c <> c') (t <> t') (s <> s')

instance Monoid Stats where
  mempty = Stats mempty mempty mempty

-- | The stats of a single number.
one :: Int -> Stats
one n = Stats {count = Sum 1, total = Sum n, spread = Spread n n}

-- | The stats of every number in a list, a tree or anything else that is Foldable.
statsOf :: Foldable t => t Int -> Stats
statsOf = foldMap one

-- The average isn't a field, because two averages can't be combined into the average of
-- everything. A count and a total can.

-- | The average, if there were any numbers.
average :: Stats -> Maybe Double
average stats
  | count stats == 0 = Nothing
  | otherwise = Just (fromIntegral (getSum (total stats)) / fromIntegral (getSum (count stats)))
