module A05.Ex10TrustYourTools where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), arith, evalCond, evalExpr)
import A03.Ex10Bisect (Interval (..))
import A05.Ex07ShrinkWell (shrinkExpr)
import A05.Ex09RandomPrograms (conds, exprs)
import Test.QuickCheck

-- TASK: write these three laws. PROBLEM.md gives their types.
--   simplifyLaw   for every function that simplifies expressions
--   oppositeLaw   for every function that gives the opposite of a condition
--   intervalLaw   for every function that combines two intervals
