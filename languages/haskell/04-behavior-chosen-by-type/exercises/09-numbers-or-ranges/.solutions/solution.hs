module A04.Ex09NumbersOrRanges where

import A01.Ex10Store (Store, readVar)
import A02.Ex08Expressions (ArithOp (..), Expr (..), Fault (..), arith)
import A03.Ex10Bisect (Interval (..))

-- Later aspects and the capstone import this module, so keep this class as it is.

-- | Types that your language can use as its numbers.
class Domain v where
  number :: Int -> v
  combine :: ArithOp -> v -> v -> v

instance Domain Int where
  number n = n
  combine = arith

-- The result holds every number you can get by picking one from each side.

instance Domain Interval where
  number n = Interval n n
  combine Add (Interval a b) (Interval c d) = Interval (a + c) (b + d)
  combine Sub (Interval a b) (Interval c d) = Interval (a - d) (b - c)
  combine Mul (Interval a b) (Interval c d) = Interval (minimum corners) (maximum corners)
    where
      corners = [a * c, a * d, b * c, b * d]

-- This is evalExpr from exercise 02/08 with `Int` taken out of its type. It can't tell
-- numbers from ranges, so it can't treat one of them differently by accident.

evalIn :: Domain v => Store v -> Expr -> Either Fault v
evalIn _ (Lit n) = Right (number n)
evalIn store (Var name) = case readVar name store of
  Nothing -> Left (Unbound name)
  Just value -> Right value
evalIn store (Arith op a b) = case evalIn store a of
  Left fault -> Left fault
  Right x -> fmap (combine op x) (evalIn store b)
