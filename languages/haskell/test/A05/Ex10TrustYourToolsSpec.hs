{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A02.Ex08Expressions (ArithOp (..), Cond (..), Expr (..), RelOp (..), arith, opposite)
import A02.Ex10Simplify (simplify)
import A03.Ex10Bisect (Interval (..))
import A04.Ex09NumbersOrRanges (combine)
import A05.Ex10TrustYourTools
import LawKit
import Test.QuickCheck (Property)
import TestKit

main :: IO ()
main = exercise $ do
  it "simplifyLaw accepts your simplify" $ accepts (simplifyLaw simplify)
  it "simplifyLaw accepts one that does nothing" $ accepts (simplifyLaw id)
  it "simplifyLaw catches turning 0 - y into y" $
    rejects (simplifyLaw (everywhere (\e -> case e of Arith Sub (Lit 0) y -> y; _ -> e)))
  it "simplifyLaw catches turning x * 0 into x" $
    rejects (simplifyLaw (everywhere (\e -> case e of Arith Mul x (Lit 0) -> x; _ -> e)))
  it "simplifyLaw catches turning x - (y - z) into (x - y) - z" $
    rejects (simplifyLaw (everywhere (\e -> case e of Arith Sub x (Arith Sub y z) -> Arith Sub (Arith Sub x y) z; _ -> e)))
  it "simplifyLaw catches turning x - x into 1" $
    rejects (simplifyLaw (everywhere (\e -> case e of Arith Sub x y | x == y -> Lit 1; _ -> e)))
  it "simplifyLaw catches one that makes expressions larger" $ rejects (simplifyLaw (\e -> Arith Add e (Lit 0)))
  it "oppositeLaw accepts your opposite" $ accepts (oppositeLaw opposite)
  it "oppositeLaw catches one that does nothing" $ rejects (oppositeLaw id)
  it "oppositeLaw catches turning a < b into b < a" $
    rejects (oppositeLaw (\c -> case c of Rel Lt a b -> Rel Lt b a; _ -> opposite c))
  it "oppositeLaw catches turning a <= b into b <= a" $
    rejects (oppositeLaw (\c -> case c of Rel Le a b -> Rel Le b a; _ -> opposite c))
  it "oppositeLaw catches turning a != b into a < b" $
    rejects (oppositeLaw (\c -> case c of Rel Eq a b -> Rel Lt a b; _ -> opposite c))
  it "intervalLaw accepts your combine" $ accepts (intervalLaw combine)
  it "intervalLaw catches subtracting the matching ends" $
    rejects (intervalLaw (\op a b -> if op == Sub then Interval (lo a - lo b) (hi a - hi b) else exact op a b))
  it "intervalLaw catches multiplying only the matching ends" $
    rejects (intervalLaw (\op a b -> if op == Mul then Interval (lo a * lo b) (hi a * hi b) else exact op a b))
  it "intervalLaw catches forgetting that two negatives can give the largest product" $
    rejects (intervalLaw (\op a b -> if op == Mul then hull [lo a * hi b, hi a * lo b, hi a * hi b] else exact op a b))
  it "intervalLaw catches a range that's wide enough for anything" $
    rejects (intervalLaw (\_ _ _ -> Interval (-1000000) 1000000))
  it "intervalLaw catches a range that's one too wide" $
    rejects (intervalLaw (\op a b -> let Interval l h = exact op a b in Interval l (h + 1)))
  where
    accepts, rejects :: Property -> Expectation
    accepts = holds
    rejects = catchesABug
    everywhere rule (Arith op a b) = rule (Arith op (everywhere rule a) (everywhere rule b))
    everywhere _ e = e
    hull ns = Interval (minimum ns) (maximum ns)
    exact op (Interval a b) (Interval c d) = hull [arith op x y | x <- [a, b], y <- [c, d]]
