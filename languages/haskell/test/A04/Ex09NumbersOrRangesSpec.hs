{-# OPTIONS_GHC -fdefer-out-of-scope-variables -Wno-deferred-out-of-scope-variables #-}

module Main (main) where

import A01.Ex10Store (Store)
import A02.Ex08Expressions (ArithOp (..), Expr (..), Fault (..), evalExpr)
import A03.Ex10Bisect (Interval (..))
import A04.Ex09NumbersOrRanges
import TestKit

main :: IO ()
main = exercise $ do
  it "a number as an Int and as an Interval" $ (number 5, number 5) `shouldBe` (5 :: Int, Interval 5 5)
  it "combining Ints is ordinary arithmetic" $ [combine op 7 3 | op <- [Add, Sub, Mul]] `shouldBe` [10, 4, 21 :: Int]
  it "adding ranges" $ combine Add (Interval 1 3) (Interval 10 20) `shouldBe` Interval 11 23
  it "subtracting ranges" $ combine Sub (Interval 1 3) (Interval 10 20) `shouldBe` Interval (-19) (-7)
  it "multiplying ranges" $ combine Mul (Interval 2 3) (Interval 10 20) `shouldBe` Interval 20 60
  it "multiplying ranges with negative numbers" $
    ( combine Mul (Interval (-3) 2) (Interval 4 5),
      combine Mul (Interval (-3) 2) (Interval (-7) 1),
      combine Mul (Interval (-3) (-2)) (Interval (-5) (-4))
    )
      `shouldBe` (Interval (-15) 10, Interval (-14) 21, Interval 8 15)
  it "evalIn on Ints agrees with evalExpr (2,812 expressions)" $
    take 1 [e | e <- expressions, evalIn numbers e /= evalExpr numbers e] `shouldBe` []
  it "the same expression, on numbers and on ranges" $
    (evalIn numbers byteSum, evalIn ranges byteSum) `shouldBe` (Right 1041, Right (Interval 0 65535))
  it "a missing variable is a fault in both" $
    (evalIn numbers (Var "z"), evalIn ranges (Arith Add (Var "z") (Var "q")))
      `shouldBe` (Left (Unbound "z"), Left (Unbound "z"))
  it "a range holds every result that its numbers can give" $
    take 1 [(e, x, y) | e <- expressions, x <- [-2 .. 1], y <- [1, 2], not (e `coversResultFor` (x, y))] `shouldBe` []
  where
    numbers = [("x", 4), ("y", 17)] :: Store Int
    ranges = [("x", Interval 0 255), ("y", Interval 0 255)]
    byteSum = Arith Add (Arith Mul (Var "x") (Lit 256)) (Var "y")
    combineAll es = [Arith op a b | op <- [Add, Sub, Mul], a <- es, b <- es]
    atoms = [Lit 2, Lit (-1), Var "x", Var "y"]
    expressions = atoms ++ combineAll atoms ++ [Arith op a b | op <- [Add, Sub, Mul], a <- combineAll atoms, b <- take 19 (combineAll atoms)]
    coversResultFor e (x, y) =
      case (evalIn [("x", x), ("y", y)] e, evalIn [("x", Interval (-2) 1), ("y", Interval 1 2)] e) of
        (Right result, Right (Interval a b)) -> a <= result && result <= b
        _ -> False
