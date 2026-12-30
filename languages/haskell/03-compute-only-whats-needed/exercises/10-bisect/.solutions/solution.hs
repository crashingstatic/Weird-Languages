module A03.Ex10Bisect where

import A01.Ex09MaybeInsteadOfNull (safeHead)
import A03.Ex09TreeOfChoices (Step (..), dfs, unfoldTree)

-- Later aspects and the capstone import this module, so keep these types as they are.

-- | Every whole number from `lo` to `hi`, including both. If `lo` is larger, there are none.
data Interval = Interval {lo :: Int, hi :: Int}
  deriving (Eq, Show)

-- | What a test can say about a whole interval without trying each number.
data Verdict
  = Always -- every number in it passes
  | Never -- no number in it passes
  | Unsure
  deriving (Eq, Show)

halves :: Interval -> (Interval, Interval)
halves (Interval a b) = (Interval a middle, Interval (middle + 1) b)
  where
    -- (a + b) `div` 2 can go past the largest Int. This can't when a isn't negative.
    middle = a + (b - a) `div` 2

-- The tree holds every way to split the interval, down to single numbers. dfs looks at
-- the smallest numbers first, and safeHead stops at the first answer, so nearly all of the
-- tree is never built.

bisect :: (Interval -> Verdict) -> Interval -> Maybe Int
bisect test = safeHead . dfs . unfoldTree step
  where
    step range@(Interval a b)
      | a > b = NoAnswer
      | otherwise = case test range of
          Always -> Answer a
          Never -> NoAnswer
          Unsure
            | a == b -> NoAnswer
            | otherwise -> uncurry Split (halves range)
