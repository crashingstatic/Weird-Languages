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

instance Semigroup Stats where
  (<>) = _

instance Monoid Stats where
  mempty = _

-- | The stats of a single number.
one :: Int -> Stats
one = _

-- | The stats of every number in a list, a tree or anything else that is Foldable.
statsOf :: Foldable t => t Int -> Stats
statsOf = _

-- | The average, if there were any numbers.
average :: Stats -> Maybe Double
average = _
