module A05.Ex07ShrinkWell where

import A02.Ex08Expressions (Expr (..))
import Test.QuickCheck

-- | Simpler versions of an expression, with the biggest steps first.
shrinkExpr :: Expr -> [Expr]
shrinkExpr = _
