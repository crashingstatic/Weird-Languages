module A04.Ex09NumbersOrRanges where

import A01.Ex10Store (Store, readVar)
import A02.Ex08Expressions (ArithOp (..), Expr (..), Fault (..), arith)
import A03.Ex10Bisect (Interval (..))

-- Later aspects and the capstone import this module, so keep this class as it is.

-- | Types that your language can use as its numbers.
class Domain v where
  number :: Int -> v
  combine :: ArithOp -> v -> v -> v

-- TASK: write these two instances.

instance Domain Int where
  number = _
  combine = _

instance Domain Interval where
  number = _
  combine = _

-- TASK: write this function. PROBLEM.md gives its type.
--   evalIn    the value of an expression, in any Domain
