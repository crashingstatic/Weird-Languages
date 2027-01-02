module A02.Ex10Simplify where

import A02.Ex08Expressions (ArithOp (..), Expr (..), arith)

-- The two sides are simplified first, so by the time a rule looks at them they are as
-- small as they'll get. One pass is enough.

simplify :: Expr -> Expr
simplify (Arith op a b) = combine op (simplify a) (simplify b)
simplify e = e

-- Each rule is one line. There's no rule for 0 - y, because that isn't y.

combine :: ArithOp -> Expr -> Expr -> Expr
combine op (Lit a) (Lit b) = Lit (arith op a b)
combine Add x (Lit 0) = x
combine Add (Lit 0) y = y
combine Sub x (Lit 0) = x
combine Mul x (Lit 1) = x
combine Mul (Lit 1) y = y
combine Mul _ (Lit 0) = Lit 0
combine Mul (Lit 0) _ = Lit 0
combine op a b = Arith op a b
