module A05.Ex07ShrinkWell where

import A02.Ex08Expressions (Expr (..))
import Test.QuickCheck

-- We don't need to know what the bug is. We only offer simpler versions, and QuickCheck
-- keeps the first one that still fails. Trying a whole side first throws away half of the
-- expression in one step.

-- | Simpler versions of an expression, with the biggest steps first.
shrinkExpr :: Expr -> [Expr]
shrinkExpr (Lit n) = map Lit (shrink n)
shrinkExpr (Var _) = []
shrinkExpr (Arith op a b) =
  [a, b]
    ++ [Arith op a' b | a' <- shrinkExpr a]
    ++ [Arith op a b' | b' <- shrinkExpr b]
