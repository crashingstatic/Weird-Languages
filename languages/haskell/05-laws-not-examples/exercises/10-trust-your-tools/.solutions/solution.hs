module A05.Ex10TrustYourTools where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), arith, evalCond, evalExpr)
import A03.Ex10Bisect (Interval (..))
import A05.Ex07ShrinkWell (shrinkExpr)
import A05.Ex09RandomPrograms (conds, exprs)
import Test.QuickCheck

-- Random expressions, but every small value for the variables. Most mistakes about
-- comparing show up only when two sides are equal, and random values rarely are.

stores :: [[(String, Int)]]
stores = [[("a", a), ("b", b)] | a <- [-3 .. 3], b <- [-3 .. 3]]

simplifyLaw :: (Expr -> Expr) -> Property
simplifyLaw simpler = forAllShrink (exprs ["a", "b"]) shrinkExpr correct
  where
    correct e = size (simpler e) <= size e && all (\store -> evalExpr store (simpler e) == evalExpr store e) stores
    size :: Expr -> Int
    size (Arith _ a b) = 1 + size a + size b
    size _ = 1

oppositeLaw :: (Cond -> Cond) -> Property
oppositeLaw flipped = forAll (conds ["a", "b"]) correct
  where
    correct c = all (\store -> evalCond store (flipped c) == fmap not (evalCond store c)) stores

-- "Holds every possible result" isn't enough: a range from the smallest Int to the largest
-- does that. For small ranges we can work out the exact answer by trying everything.

intervalLaw :: (ArithOp -> Interval -> Interval -> Interval) -> Property
intervalLaw combineRanges = forAll (elements [minBound ..]) (\op -> forAll range (\x -> forAll range (correct op x)))
  where
    range = (\start width -> Interval start (start + width)) <$> choose (-6, 6) <*> choose (0, 5)
    correct op x y = combineRanges op x y == Interval (minimum results) (maximum results)
      where
        results = [arith op n m | n <- [lo x .. hi x], m <- [lo y .. hi y]]
