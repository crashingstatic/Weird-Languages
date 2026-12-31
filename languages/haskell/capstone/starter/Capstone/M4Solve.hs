module Capstone.M4Solve where

import A01.Ex09MaybeInsteadOfNull (safeHead)
import A01.Ex10Store (Name, Store, writeVar)
import A02.Ex08Expressions (Cond (..), Expr (..), RelOp (..))
import A03.Ex09TreeOfChoices (Step (..), dfs, unfoldTree)
import A03.Ex10Bisect (Interval (..), Verdict (..), halves)
import A04.Ex09NumbersOrRanges (evalIn)

-- | What a condition is for every choice of values from these ranges.
judge :: Store Interval -> Cond -> Verdict
judge box condition = _

-- | Values from these ranges that make all the conditions true, if there are any. Every
-- variable of the store gets a value.
solve :: Store Interval -> [Cond] -> Maybe (Store Int)
solve box conds = _
