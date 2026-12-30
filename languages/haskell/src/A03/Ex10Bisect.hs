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

-- TASK: write these functions. PROBLEM.md gives their types.
--   halves    split an interval in two
--   bisect    the smallest number that passes, if there is one
